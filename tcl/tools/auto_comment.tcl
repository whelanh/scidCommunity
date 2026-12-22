# Copyright (C) 2025-2026 Hugh Whelan
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later

############################################################
### Auto Comment - AI-generated chess commentary
### Queries engine evaluation APIs and uses an LLM (Gemini,
### DeepSeek, Ollama Cloud, an OpenAI-compatible endpoint, a
### local model, or OpenCode Console) to generate natural
### language commentary.

namespace eval ::auto_comment {
    # LLM provider, one value for every path:
    #   none    no model at all - no request is ever made
    #   local   any Ollama-style server (ollama, LM Studio's Ollama endpoint)
    #   ollama  Ollama's hosted service. Its own channel, not a typed URL: the
    #           native API lives at https://ollama.com/api (chat, tags) and the
    #           OpenAI-compatible one at https://ollama.com/v1, so "https://
    #           ollama.com/api" typed into the generic channel answers 404 on
    #           every /v1 path
    #   openai  any OpenAI-compatible endpoint: DeepSeek, Gemini's compatibility
    #           endpoint, vLLM, LM Studio, a gateway...
    #   opencode OpenCode Console's model gateway, which is OpenAI-compatible
    #   pgs     Phoenix Grove's API, an OpenAI-compatible endpoint with its own
    #           documented reasoning_effort scale and models; its own channel so
    #           that knowledge belongs to the provider, not to whichever URL a
    #           user happens to type into the generic endpoint field
    #   gemini  Google's native API   (kept until Game Comment is retired)
    #   deepseek DeepSeek's native API (kept until Game Comment is retired)
    # The default is "none": a review is complete without prose, and a machine
    # with no model should behave exactly like one whose owner has not chosen a
    # model yet. Nothing is sent anywhere until someone picks a provider, and an
    # existing install keeps whatever it already stored.
    options.store ::auto_comment::provider "none"

    # Local (Ollama-style) settings
    options.store ::auto_comment::localUrl "http://localhost:11434"
    options.store ::auto_comment::localModel ""

    # OpenAI-compatible settings
    options.store ::auto_comment::openaiUrl "https://api.deepseek.com"
    options.store ::auto_comment::openaiKey ""
    options.store ::auto_comment::openaiModel ""

    # Ollama Cloud settings. The base is fixed here rather than typed: the
    # hosted service is the one endpoint whose URL a user gets wrong, because
    # the native API and the OpenAI-compatible API sit under different roots.
    #
    # The channel speaks the native API (api/chat, api/tags). That is the whole
    # of it: the OpenAI and Anthropic compatibility layers are documented as
    # subsets of it, and the native one carries what this feature needs - the
    # answer in message.content with thinking kept in its own field, and a model
    # list that says which models can chat at all.
    options.store ::auto_comment::ollamaKey ""
    options.store ::auto_comment::ollamaModel ""
    variable ollamaBase "https://ollama.com/api"
    variable ollamaKeyUrl "https://ollama.com/settings/keys"

    # OpenCode Console settings. The gateway itself is a commercial service, so
    # both roots live here where a rename or a path change is one line.
    # Its model list is a sibling of the chat root, not a child of it:
    # .../inference/v1/models answers, .../inference/openai/v1/models does not.
    options.store ::auto_comment::opencodeKey ""
    options.store ::auto_comment::opencodeModel ""
    variable opencodeBase      "https://opencode.ai/inference/openai"
    variable opencodeModelsUrl "https://opencode.ai/inference/v1/models"

    # Phoenix Grove settings. The chat endpoint is OpenAI-compatible; its model
    # reference (api.pgsgrove.com/docs) documents the reasoning_effort scale and
    # which models think by default, and that knowledge lives on this provider
    # rather than in the generic OpenAI-compatible channel. The model list comes
    # from the API's Ollama-compatible /api/tags: chat models only, with the
    # :latest tag stripped (the chat API takes the bare id).
    options.store ::auto_comment::pgsKey ""
    options.store ::auto_comment::pgsModel "glm-5.3"
    variable pgsBase    "https://api.pgsgrove.com/v1"
    variable pgsApiBase "https://api.pgsgrove.com/api"
    variable pgsDocsUrl "https://api.pgsgrove.com/docs/reasoning"

    # Scratch model for "none": the dialogs bind their model field to one
    # variable per provider, and without this the empty provider kept showing
    # Gemini's model name next to "LLM Provider: none". Never persisted.
    variable noModel ""

    # Gemini settings
    options.store ::auto_comment::apiKey ""
    options.store ::auto_comment::model "gemini-3.6-flash"

    # DeepSeek settings
    options.store ::auto_comment::deepseekApiKey ""
    options.store ::auto_comment::deepseekModel "deepseek-v4-pro"

    variable geminiApiBase "https://generativelanguage.googleapis.com/v1beta/models"
    variable deepseekApiBase "https://api.deepseek.com"

    # Total time limit in seconds: 0 is no limit, otherwise a whole number in
    # the range sc_httpPost accepts. It replaces every fixed per-request cut in
    # the coach request path.
    options.store ::auto_comment::requestCeiling 0

    # Give up after no reply for, in minutes: nothing received for this long
    # fails the request with "nothing arrived for N minutes". 0 turns it off.
    options.store ::auto_comment::idleTimeout 5

    # Reasoning effort for the active provider's own control. "model default"
    # sends no effort parameter, which is what every request did before this
    # setting existed.
    options.store ::auto_comment::reasoningEffort "model default"

    # Saved coach presets: a dict of name -> settings. It records which key
    # field a preset uses, never the key itself.
    options.store {::reviewopt(coach_presets)} {}
    
    # Log file for Windows GUI (fallback when stderr unavailable)
    variable logFile ""

    # Debug logging is opt-in: release builds must not write to stderr/stdout
    # (a stray console can break the Windows GUI build). Set the
    # SCID_AUTOCOMMENT_DEBUG environment variable to enable it when developing.
    variable debugEnabled [expr {[info exists ::env(SCID_AUTOCOMMENT_DEBUG)] ? 1 : 0}]
}

# ::auto_comment::logDebug
#   Writes debug messages to stderr (Linux/macOS) or a log file (Windows GUI).
#   Does nothing unless debug logging has been enabled (see debugEnabled).
#
proc ::auto_comment::logDebug {message} {
    variable debugEnabled
    variable logFile

    if {![info exists debugEnabled] || !$debugEnabled} { return }

    # Try stderr first (works on Linux/macOS terminal)
    if {[catch {puts stderr $message}]} {
        # Fallback: write to a log file (for Windows GUI)
        if {$logFile eq ""} {
            set logDir [file join [pwd] "logs"]
            catch {file mkdir $logDir}
            set logFile [file join $logDir "auto_comment_debug.log"]
        }
        set fd [open $logFile "a"]
        puts $fd $message
        close $fd
    } else {
        flush stderr
    }
}

# ::auto_comment::providerList
#   The values the settings combo offers, in the order it shows them.
proc ::auto_comment::providerList {} {
    return {none local ollama openai opencode pgs gemini deepseek}
}

# ::auto_comment::providerLabel
#   What the provider combo shows for a stored id. The options file stores the
#   id, so the two must be different strings for the two channels a user cannot
#   tell apart from an id: "local" and "ollama" are both Ollama to anyone who
#   does not already know that one is a server on this machine and the other is
#   a paid hosted service. The label says which is which; the id never changes.
proc ::auto_comment::providerLabel {provider} {
    switch -- $provider {
        none     { return "No model" }
        local    { return "Ollama - local server" }
        ollama   { return "Ollama Cloud (hosted)" }
        openai   { return "OpenAI-compatible endpoint" }
        opencode { return "OpenCode Console" }
        pgs      { return "Phoenix Grove" }
        gemini   { return "Google Gemini" }
        deepseek { return "DeepSeek" }
    }
    return $provider
}

# ::auto_comment::activeModelLabel
#   The model an answer would come from, for a record of what was used, or ""
#   when no ready provider is configured. The model alone: the record says which
#   model wrote the prose, and the provider is an implementation detail of how it
#   was reached - "glm-5.3", not "OpenAI-compatible endpoint glm-5.3".
proc ::auto_comment::activeModelLabel {} {
    if {[providerReady] ne ""} { return "" }
    # providerReady checks the URL and the model, but a key over plain http to
    # a remote host is refused by chatSpec before any request. Do not record a
    # model that configuration can never call.
    if {$::auto_comment::provider eq "openai" &&
        [cleartextKeyError $::auto_comment::openaiUrl $::auto_comment::openaiKey] ne ""} {
        return ""
    }
    set model ""
    switch -- $::auto_comment::provider {
        local    { set model $::auto_comment::localModel }
        ollama   { set model $::auto_comment::ollamaModel }
        openai   { set model $::auto_comment::openaiModel }
        opencode { set model $::auto_comment::opencodeModel }
        pgs      { set model $::auto_comment::pgsModel }
        gemini   { set model $::auto_comment::model }
        deepseek { set model $::auto_comment::deepseekModel }
        default  { return "" }
    }
    if {$model eq ""} { return "" }
    return $model
}

# ::auto_comment::providerLabels
#   The combobox values: one label per stored id, in providerList order.
proc ::auto_comment::providerLabels {} {
    set out {}
    foreach id [::auto_comment::providerList] {
        lappend out [::auto_comment::providerLabel $id]
    }
    return $out
}

# ::auto_comment::providerFromLabel
#   The stored id behind a label, or "" when the label belongs to no provider.
#   Matching is exact: a hand-edited options file or a stale dialog is not a
#   reason to guess which channel the user meant.
proc ::auto_comment::providerFromLabel {label} {
    set want [string trim $label]
    foreach id [::auto_comment::providerList] {
        if {[::auto_comment::providerLabel $id] eq $want} { return $id }
    }
    return ""
}

# ::auto_comment::providerReady
#   Empty when the selected provider has what it needs, otherwise the reason it
#   cannot run - shown to the user instead of a request that silently fails.
proc ::auto_comment::providerReady {} {
    switch -- $::auto_comment::provider {
        none     { return "no model selected" }
        local {
            if {$::auto_comment::localUrl eq ""} { return "no local endpoint set" }
            if {$::auto_comment::localModel eq ""} { return "no local model selected" }
            return ""
        }
        openai {
            if {$::auto_comment::openaiUrl eq ""} { return "no endpoint set" }
            if {$::auto_comment::openaiModel eq ""} { return "no model selected" }
            return ""
        }
        ollama {
            # The hosted service refuses an unauthenticated chat request, and its
            # model list answers without one, so a missing key is caught here
            # instead of arriving as a 401 after the game has been scanned.
            if {$::auto_comment::ollamaKey eq ""} { return "no Ollama Cloud key set" }
            if {$::auto_comment::ollamaModel eq ""} { return "no Ollama model selected" }
            return ""
        }
        opencode {
            # the gateway requires the header for every paid model, so a missing
            # key is a refusal here rather than a 401 from the endpoint
            if {$::auto_comment::opencodeKey eq ""} { return "no OpenCode key set" }
            if {$::auto_comment::opencodeModel eq ""} { return "no OpenCode model selected" }
            return ""
        }
        pgs {
            if {$::auto_comment::pgsKey eq ""} { return "no Phoenix Grove key set" }
            if {$::auto_comment::pgsModel eq ""} { return "no Phoenix Grove model selected" }
            return ""
        }
        gemini {
            if {$::auto_comment::apiKey eq ""} { return "no Gemini key set" }
            if {$::auto_comment::model eq ""} { return "no Gemini model selected" }
            return ""
        }
        deepseek {
            if {$::auto_comment::deepseekApiKey eq ""} { return "no DeepSeek key set" }
            if {$::auto_comment::deepseekModel eq ""} { return "no DeepSeek model selected" }
            return ""
        }
    }
    return "unknown provider: $::auto_comment::provider"
}

# ::auto_comment::baseUrl
#   Normalise an API base the user typed. Both forms of the same endpoint are
#   accepted - "https://api.openai.com" and "https://api.openai.com/v1" - so a
#   caller can always append its own "/v1/..." path without doubling the version
#   segment. Trailing slashes are dropped too.
proc ::auto_comment::baseUrl {url} {
    set base [string trim [string trimright $url /]]
    regsub -nocase {/v1$} $base "" base
    return [string trimright $base /]
}

# ::auto_comment::urlHost
#   The host of an http(s) URL, without userinfo, port or brackets. "" when the
#   string is not an absolute URL.
proc ::auto_comment::urlHost {url} {
    if {![regexp -nocase {^[a-z][a-z0-9+.-]*://([^/?#]*)} [string trim $url] -> auth]} {
        return ""
    }
    set auth [string range $auth [expr {[string last "@" $auth] + 1}] end]
    if {[string match {\[*} $auth]} {
        return [string range $auth 0 [string first "\]" $auth]]
    }
    return [lindex [split $auth ":"] 0]
}

# ::auto_comment::isLoopbackHost
#   True for a host that never leaves this machine. vLLM and LM Studio answer on
#   http://localhost:8000, so loopback is the one place a cleartext request is
#   not a leak.
proc ::auto_comment::isLoopbackHost {host} {
    set h [string tolower [string trim $host]]
    if {[string match {\[*} $h]} { set h [string range $h 1 end-1] }
    if {$h in {localhost 127.0.0.1 ::1}} { return 1 }
    return [regexp {^127\.[0-9]+\.[0-9]+\.[0-9]+$} $h]
}

# ::auto_comment::cleartextKeyError
#   "" when it is safe to send an API key to $url, otherwise the reason to
#   refuse. A key over http to a remote host would go out in clear text; the
#   endpoint may still be used without a key (the dialog says to leave it empty
#   when the endpoint needs none).
proc ::auto_comment::cleartextKeyError {url key} {
    if {$key eq ""} { return "" }
    if {[regexp -nocase {^https://} [string trim $url]]} { return "" }
    if {[::auto_comment::isLoopbackHost [::auto_comment::urlHost $url]]} { return "" }
    return "refusing to send the API key in clear text to \"$url\": use https, or clear the key when the endpoint needs none"
}

# ::auto_comment::requestCeilingValue
#   The total time limit in seconds: 0 for no limit, otherwise the stored whole
#   number when it is inside the range the transport accepts (sc_httpPost is
#   the authority). A stored value outside that range (a hand-edited options
#   file) is read as no limit.
proc ::auto_comment::requestCeilingValue {} {
    variable requestCeiling
    if {[string is integer -strict $requestCeiling] \
            && $requestCeiling >= 1 && $requestCeiling <= 3600} {
        return $requestCeiling
    }
    return 0
}

# ::auto_comment::ceilingError
#   Why a Total time limit value cannot be stored, or "" when it can. 0 is no
#   limit; a finite limit is the range sc_httpPost accepts.
proc ::auto_comment::ceilingError {value} {
    set text [string trim $value]
    if {![string is integer -strict $text] || $text < 0 || $text > 3600} {
        return "The total time limit is a whole number of seconds from 1 to 3600, or No limit."
    }
    return ""
}

# ::auto_comment::idleTimeoutValue
#   The reply timeout in minutes: 0 when off, otherwise the stored whole number
#   within the range the settings field accepts.
proc ::auto_comment::idleTimeoutValue {} {
    variable idleTimeout
    if {[string is integer -strict $idleTimeout] \
            && $idleTimeout >= 0 && $idleTimeout <= 1440} {
        return $idleTimeout
    }
    return 5
}

# ::auto_comment::idleTimeoutSeconds
#   The idle timeout in seconds, the unit the transports take; 0 turns it off.
proc ::auto_comment::idleTimeoutSeconds {} {
    return [expr {[::auto_comment::idleTimeoutValue] * 60}]
}

# ::auto_comment::idleError
#   Why a Give up after no reply for value cannot be stored, or "" when it can.
proc ::auto_comment::idleError {value} {
    set text [string trim $value]
    if {![string is integer -strict $text] || $text < 0 || $text > 1440} {
        return "The reply timeout is a whole number of minutes from 0 to 1440."
    }
    return ""
}

# ::auto_comment::timeoutArgs
#   The curl flag that carries a request's whole-request ceiling. A ceiling of 0
#   leaves --max-time out, so the request has no total bound. The reply timeout
#   is a silence gap, not a throughput average: curl's --speed-limit/--speed-time
#   abort a slow trickle whose average falls below one byte per second even
#   while bytes keep arriving, so the asynchronous transports enforce the gap
#   themselves (armIdleTimer, and the native xferinfo callback).
proc ::auto_comment::timeoutArgs {timeout idle} {
    set args {}
    if {$timeout > 0} { lappend args --max-time $timeout }
    return $args
}

# ::auto_comment::idleMessage
#   The failure text for a request that received nothing for the idle timeout.
#   The prose queue classifies this phrase as transient and may retry it.
proc ::auto_comment::idleMessage {idleSeconds} {
    if {$idleSeconds > 0 && $idleSeconds % 60 == 0} {
        set minutes [expr {$idleSeconds / 60}]
        return "nothing arrived for $minutes minute[expr {$minutes == 1 ? "" : "s"}]"
    }
    return "nothing arrived for $idleSeconds second[expr {$idleSeconds == 1 ? "" : "s"}]"
}

# ::auto_comment::curlTimeoutReason
#   Rewrite curl's own slow-transfer text to the idle message when the idle
#   timer ended the request: curl reports exit 28 --speed-time as "Operation
#   too slow", which names the mechanism rather than what the user needs.
proc ::auto_comment::curlTimeoutReason {reason idleSeconds} {
    if {$idleSeconds > 0 && [string match -nocase {*Operation too slow*} $reason]} {
        return [::auto_comment::idleMessage $idleSeconds]
    }
    return $reason
}

# ::auto_comment::writeRequestFile
#   Write a request body to a fresh file and return its path. The name is
#   unpredictable and the file is created exclusively and owner-only, so neither
#   a pre-created file or symlink nor another local account can reach the body:
#   it carries the prompt, and the prompt carries game data.
proc ::auto_comment::writeRequestFile {body {tag chat}} {
    set dir [::auto_comment::getTempDir]
    for {set attempt 0} {$attempt < 10} {incr attempt} {
        set name "auto_comment_${tag}_[pid]_[clock seconds]_[clock clicks]_[expr {int(rand() * 1000000)}].json"
        set path [file join $dir $name]
        # EXCL prevents substitution, 0600 prevents reading: a shared /tmp uses
        # 0644 by default, which is world-readable while curl runs.
        if {[catch {set fd [open $path {WRONLY CREAT EXCL} 0600]}]} { continue }
        # The request is JSON that must go out as UTF-8 whatever the Windows code
        # page is: a player name with an accent written as cp1252 is not JSON any
        # server will parse, and the failure reads as a bad URL.
        if {[catch {
            fconfigure $fd -translation binary
            puts -nonewline $fd [encoding convertto utf-8 $body]
            close $fd
        } err]} {
            catch {close $fd}
            catch {file delete -force $path}
            return -code error $err
        }
        return $path
    }
    return -code error "cannot create a request file in $dir"
}

# ::auto_comment::writeCurlConfig
#   Write the auth header to a curl config file and return its path.
#
#   The key must not go in curl's arguments: any local user can read another
#   process's argv with ps or /proc, which would undo the 0600 options file.
#   "header = ..." in a config file is the documented way to pass it without
#   an argument, and the file is created owner-only by writeRequestFile.
proc ::auto_comment::writeCurlConfig {header {tag auth}} {
    set value [string map [list "\\" "\\\\" "\"" "\\\""] $header]
    return [::auto_comment::writeRequestFile "header = \"$value\"\n" $tag]
}

# ::auto_comment::chatEndpoint
#   The URL a chat request goes to for the selected provider.
proc ::auto_comment::chatEndpoint {} {
    switch -- $::auto_comment::provider {
        local  { return "[::auto_comment::baseUrl $::auto_comment::localUrl]/api/chat" }
        ollama { return "$::auto_comment::ollamaBase/chat" }
        openai {
            set base [::auto_comment::baseUrl $::auto_comment::openaiUrl]
            # A full endpoint pasted from a provider's documentation is used as
            # it stands. Appending the path to it again is the classic 404, and
            # copying the endpoint is what people do.
            if {[string match -nocase */chat/completions $base]} { return $base }
            # Gemini's compatibility root carries its own version segment, so it
            # takes the path without the leading /v1.
            if {[string match -nocase */v1beta/openai $base]} { return "$base/chat/completions" }
            return "$base/v1/chat/completions"
        }
        opencode { return "$::auto_comment::opencodeBase/v1/chat/completions" }
        pgs      { return "$::auto_comment::pgsBase/chat/completions" }
    }
    return ""
}

# ::auto_comment::modelsUrl
#   The model-list URL that belongs to a chat base. Accepts the same forms as
#   chatEndpoint - a base with or without /v1, or the full endpoint, which is
#   what gets pasted - and keeps Gemini's compatibility root on its own version
#   segment, because /v1/models does not exist below it.
proc ::auto_comment::modelsUrl {url} {
    set base [string trim $url]
    regsub -nocase {/chat/completions$} $base "" base
    set base [::auto_comment::baseUrl $base]
    if {[string match -nocase */v1beta/openai $base]} { return "$base/models" }
    return "$base/v1/models"
}

# ::auto_comment::providerModel
#   The model id for the selected chat provider. Each generic provider keeps its
#   own model, so switching channels does not overwrite the other one's choice.
proc ::auto_comment::providerModel {} {
    switch -- $::auto_comment::provider {
        local    { return $::auto_comment::localModel }
        ollama   { return $::auto_comment::ollamaModel }
        openai   { return $::auto_comment::openaiModel }
        opencode { return $::auto_comment::opencodeModel }
        pgs      { return $::auto_comment::pgsModel }
    }
    return ""
}

# ::auto_comment::effortIsDefault
#   True when the reasoning effort setting is "the model's own default":
#   nothing is sent, which is what a request did before the setting existed.
proc ::auto_comment::effortIsDefault {value} {
    set v [string trim $value]
    return [expr {$v eq "" || $v eq "model default"}]
}

# ::auto_comment::effortLookupPending
#   True while the active channel is an Ollama one and the /api/show request
#   for its endpoint and model is still in flight (thinkingInflight). The
#   saved effort has not been checked against that model's levels yet, so a
#   request built in this window sends no think value (ollamaThinkJson). The
#   saved effort itself is left alone: the answer keeps it when the model
#   offers it and buildEffortField resets it when it does not.
proc ::auto_comment::effortLookupPending {} {
    variable thinkingInflight
    if {![info exists thinkingInflight]} { return 0 }
    set p $::auto_comment::provider
    if {$p ne "local" && $p ne "ollama"} { return 0 }
    lassign [::auto_comment::ollamaChannelTarget $p] base model
    if {$base eq "" || $model eq ""} { return 0 }
    return [dict exists $thinkingInflight [list $base $model]]
}

# ::auto_comment::ollamaThinkJson
#   The JSON value for Ollama's "think" field, or "" for the model default.
#   Nothing is sent while the /api/show answer for the active channel is in
#   flight (effortLookupPending), nor for a saved value a cached answer's
#   levels do not offer: the dialog may have closed before the answer landed,
#   so buildEffortField has not dropped it from the field yet. The discovery
#   endpoint reports boolean levels as the strings "true" and "false"; those
#   go out as JSON booleans, a named level as a JSON string.
proc ::auto_comment::ollamaThinkJson {} {
    variable reasoningEffort
    if {[::auto_comment::effortLookupPending]} { return "" }
    if {[::auto_comment::effortIsDefault $reasoningEffort]} { return "" }
    set v [string trim $reasoningEffort]
    lassign [::auto_comment::ollamaChannelTarget $::auto_comment::provider] base model
    if {$base ne "" && $model ne ""} {
        set info [::auto_comment::ollamaThinkingLookup $base $model]
        if {$info ne "" && [dict get $info status] eq "ok" &&
            $v ni [dict get $info values]} {
            return ""
        }
    }
    if {$v eq "true" || $v eq "false"} { return $v }
    if {[string is integer -strict $v]} { return $v }
    return "\"[::auto_comment::escapeJson $v]\""
}

# ::auto_comment::openaiEffortJson
#   The OpenAI-compatible effort parameter, or "" for the model default. The
#   chat completions field is reasoning_effort, the name the Phoenix Grove docs
#   document as passed through untouched (an unknown value there is not refused
#   at the gateway: it reaches the model, which may answer or fail).
proc ::auto_comment::openaiEffortJson {} {
    variable reasoningEffort
    if {[::auto_comment::effortIsDefault $reasoningEffort]} { return "" }
    set v [::auto_comment::escapeJson [string trim $reasoningEffort]]
    return ",\"reasoning_effort\":\"$v\""
}

# ::auto_comment::messagesJson
#   A conversation as the JSON array OpenAI-compatible chat and Ollama's
#   /api/chat both take: one {"role": ..., "content": ...} object per message.
#   A continuation turn (the recovery for a reply that stopped at its output
#   limit) sends the conversation so far instead of one user message.
proc ::auto_comment::messagesJson {messages} {
    set out {}
    foreach m $messages {
        set role [dict get $m role]
        set content [::auto_comment::escapeJson [dict get $m content]]
        lappend out "{\"role\":\"$role\",\"content\":\"$content\"}"
    }
    return "\[[join $out ,]\]"
}

# ::auto_comment::geminiContentsJson
#   The same conversation in Gemini's contents shape: the assistant role is
#   called model there and every turn carries a parts array.
proc ::auto_comment::geminiContentsJson {messages} {
    set out {}
    foreach m $messages {
        set role [expr {[dict get $m role] eq "assistant" ? "model" : "user"}]
        set content [::auto_comment::escapeJson [dict get $m content]]
        lappend out "{\"role\":\"$role\",\"parts\":\[{\"text\":\"$content\"}\]}"
    }
    return "\[[join $out ,]\]"
}

# ::auto_comment::chatBody
#   The request body for the selected provider. Ollama's native API takes
#   "options num_predict"; OpenAI-compatible ones take "max_tokens". Both stream,
#   so the idle timer can see a model that is thinking as bytes arriving rather
#   than silence.
#
#   messages, when non-empty, is the conversation to send (a list of {role
#   content} dicts) instead of the single user message holding prompt; that is
#   how a continuation turn carries the reply so far. effortOverride replaces
#   the configured reasoning_effort for that turn ("none" on a continuation
#   turn: the reasoning is already in the conversation and the model is asked
#   to finish the text, not to think again).
#
#   A budget of 0 (or an empty one) sends no cap at all: the key is left out, so
#   the endpoint answers with whatever it means to answer. A reasoning model
#   spends a token budget on the reasoning before it writes anything, so a cap
#   sized for the answer silently turns into a shorter answer or into none -
#   `max_tokens` is a limit on the whole completion, thinking included. The
#   answer's length is bounded where it belongs, in the prompt's own
#   instructions, and the stored text is capped by ::reviewprose. Phoenix Grove
#   is the exception: its docs clamp max_tokens to 32,768, so an uncapped
#   request asks for that documented maximum instead of leaving the field out,
#   because leaving it out lets the model's own small default output budget
#   apply and a thinking model spends all of it on reasoning.
proc ::auto_comment::chatBody {prompt {maxTokens 300} {messages ""} {effortOverride ""}} {
    set esc [::auto_comment::escapeJson $prompt]
    if {[llength $messages]} {
        set msgs [::auto_comment::messagesJson $messages]
    } else {
        set msgs "\[{\"role\":\"user\",\"content\":\"$esc\"}\]"
    }
    set capped [expr {[string is integer -strict $maxTokens] && $maxTokens > 0}]
    switch -- $::auto_comment::provider {
        local -
        ollama {
            # the native shape: Ollama's own /api/chat, which both the local
            # server and the hosted service answer
            set model [::auto_comment::escapeJson [::auto_comment::providerModel]]
            set think [::auto_comment::ollamaThinkJson]
            set extra [expr {$think eq "" ? "" : ",\"think\":$think"}]
            if {!$capped} {
                return "{\"model\":\"$model\",\"messages\":$msgs,\"stream\":true$extra}"
            }
            return "{\"model\":\"$model\",\"messages\":$msgs,\"stream\":true,\"options\":{\"num_predict\":$maxTokens}$extra}"
        }
        openai -
        opencode -
        pgs {
            set model [::auto_comment::escapeJson [::auto_comment::providerModel]]
            if {$effortOverride ne ""} {
                set effort ",\"reasoning_effort\":\"[::auto_comment::escapeJson $effortOverride]\""
            } else {
                set effort [::auto_comment::openaiEffortJson]
            }
            # Phoenix Grove clamps max_tokens to 32,768 and honours lower values.
            # When no cap is asked for, ask for that documented maximum rather
            # than leaving the field out: leaving it out lets the model's own
            # small default output budget apply, and a thinking model spends the
            # whole budget on reasoning and returns finish_reason "length" with
            # no answer at all.
            set cap 0
            if {$capped} {
                set cap $maxTokens
            } elseif {$::auto_comment::provider eq "pgs"} {
                set cap 32768
            }
            if {$cap <= 0} {
                return "{\"model\":\"$model\",\"messages\":$msgs,\"stream\":true$effort}"
            }
            return "{\"model\":\"$model\",\"messages\":$msgs,\"stream\":true,\"max_tokens\":$cap$effort}"
        }
    }
    return ""
}

# ::auto_comment::chatAuth
#   The Authorization header value, or "" when the endpoint needs no key. A local
#   server must never be sent someone's cloud key.
proc ::auto_comment::chatAuth {} {
    switch -- $::auto_comment::provider {
        ollama {
            if {$::auto_comment::ollamaKey eq ""} { return "" }
            # the hosted service is https by construction: no cleartext case
            return "Authorization: Bearer $::auto_comment::ollamaKey"
        }
        opencode {
            if {$::auto_comment::opencodeKey eq ""} { return "" }
            # the OpenCode endpoint is always https, so no cleartext case exists
            return "Authorization: Bearer $::auto_comment::opencodeKey"
        }
        pgs {
            if {$::auto_comment::pgsKey eq ""} { return "" }
            # the Phoenix Grove API is https by construction: no cleartext case
            return "Authorization: Bearer $::auto_comment::pgsKey"
        }
        openai {
            if {$::auto_comment::openaiKey eq ""} { return "" }
            # queryChat refuses this case before it gets here; keeping the check
            # means a future caller cannot send the key over cleartext either.
            if {[::auto_comment::cleartextKeyError $::auto_comment::openaiUrl $::auto_comment::openaiKey] ne ""} {
                return ""
            }
            return "Authorization: Bearer $::auto_comment::openaiKey"
        }
    }
    return ""
}

# ::auto_comment::replyText
#   Pull the assistant text out of a chat response - a single JSON object or a
#   streamed body (SSE data: lines, or Ollama's newline-delimited chunks).
#   OpenAI-compatible endpoints answer in choices[0].message.content (streamed:
#   choices[0].delta.content); Ollama in message.content. Both are read here so
#   the caller does not care which provider produced the reply.
proc ::auto_comment::replyText {raw} {
    set kind [::auto_comment::streamKind $raw]
    if {$kind eq "sse"} {
        set text [::auto_comment::openaiStreamText $raw]
        if {$text eq ""} { set text [::auto_comment::geminiStreamText $raw] }
        if {$text ne ""} { return $text }
    } elseif {$kind eq "ndjson"} {
        set text [::auto_comment::ollamaStreamText $raw]
        if {$text ne ""} { return $text }
    }
    set text [::auto_comment::extractOpenAIChoice $raw]
    if {$text eq ""} { set text [::auto_comment::extractOllamaMessage $raw] }
    return $text
}

# ::auto_comment::streamKind
#   Classifies a reply body: "sse" when it carries data: lines (OpenAI,
#   DeepSeek and Gemini streamed replies), "ndjson" when it is Ollama's one
#   JSON object per line stream, "" for a single non-streamed object.
proc ::auto_comment::streamKind {raw} {
    if {[regexp -line -nocase {^data:} $raw]} { return sse }
    # Ollama's chat replies always carry a done flag (false on every streamed
    # chunk, true on the final one), and its message object is not nested in
    # choices; a single chunk of a cut stream is still a stream.
    if {[regexp {"message"\s*:} $raw] && [regexp {"done"\s*:\s*(?:true|false)} $raw]} {
        return ndjson
    }
    set lines 0
    foreach line [split $raw "\n"] {
        set line [string trim $line]
        if {$line eq ""} { continue }
        incr lines
        if {$lines >= 2 && [string index $line 0] eq "\{" && [string index $line end] eq "\}"} {
            return ndjson
        }
    }
    return ""
}

# ::auto_comment::streamComplete
#   Whether a streamed body reached its own end marker: [DONE] or a finish
#   reason for SSE, done:true for Ollama's NDJSON. A body that is not a stream
#   counts as complete.
proc ::auto_comment::streamComplete {raw} {
    set kind [::auto_comment::streamKind $raw]
    if {$kind eq ""} { return 1 }
    if {$kind eq "ndjson"} {
        return [regexp {"done"\s*:\s*true} $raw]
    }
    # Gemini's SSE has no [DONE]: its final chunk carries finishReason and/or
    # usageMetadata. OpenAI-compatible and DeepSeek streams end at [DONE].
    if {[regexp {"finishReason"\s*:} $raw]} { return 1 }
    if {[regexp {"usageMetadata"\s*:} $raw]} { return 1 }
    if {[regexp {\[DONE\]} $raw]} { return 1 }
    return 0
}

# ::auto_comment::streamError
#   The "ERROR:" string for a streamed body that stopped before its end
#   marker, or "" when the body is complete or was never a stream. A partial
#   answer is discarded: half a reply is not the model's answer, and the
#   phrase is one the prose queue classifies as transient.
proc ::auto_comment::streamError {raw} {
    if {[::auto_comment::streamComplete $raw]} { return "" }
    return "ERROR: request failed: the reply stream ended before it finished"
}

# ::auto_comment::jsonStringEnd
#   The index of the quote closing the JSON string whose contents start at `at`
#   (just past its opening quote), or -1 when the string is unterminated. An
#   escaped quote never closes it.
proc ::auto_comment::jsonStringEnd {text at} {
    set n [string length $text]
    set esc 0
    for {set i $at} {$i < $n} {incr i} {
        set c [string index $text $i]
        if {$esc} {
            set esc 0
        } elseif {$c eq "\\"} {
            set esc 1
        } elseif {$c eq "\""} {
            return $i
        }
    }
    return -1
}

# ::auto_comment::jsonGetString text field
#   The decoded value of the first JSON string field named `field` anywhere in
#   `text`, or "" when it is absent or not a string. The scan reads the JSON
#   structure rather than matching braces: a value such as reasoning_content
#   containing "{analysis}" is skipped as one string, so a brace inside a model's
#   own text cannot hide the content field that follows it.
proc ::auto_comment::jsonGetString {text field} {
    set n [string length $text]
    set i 0
    while {$i < $n} {
        set c [string index $text $i]
        if {$c ne "\""} { incr i ; continue }
        set end [::auto_comment::jsonStringEnd $text [expr {$i + 1}]]
        if {$end < 0} { return "" }
        set rawKey [string range $text [expr {$i + 1}] [expr {$end - 1}]]
        set j [expr {$end + 1}]
        while {$j < $n && [string first [string index $text $j] " \t\r\n"] >= 0} { incr j }
        if {$j < $n && [string index $text $j] eq ":"} {
            incr j
            while {$j < $n && [string first [string index $text $j] " \t\r\n"] >= 0} { incr j }
            if {$j < $n && [string index $text $j] eq "\""} {
                set vend [::auto_comment::jsonStringEnd $text [expr {$j + 1}]]
                if {$vend < 0} { return "" }
                if {[::auto_comment::unescapeJson $rawKey] eq $field} {
                    return [::auto_comment::unescapeJson [string range $text [expr {$j + 1}] [expr {$vend - 1}]]]
                }
                set i [expr {$vend + 1}]
                continue
            }
            # An object or array value: scan inside it for the field. A literal
            # value (number/true/false/null) is skipped by the next iterations.
            set i $j
            continue
        }
        set i [expr {$end + 1}]
    }
    return ""
}

# ::auto_comment::openaiStreamText
#   The answer text from an OpenAI-compatible SSE stream: the concatenation of
#   choices[0].delta.content. Reasoning deltas are ignored - only "content"
#   is read, and a separate reasoning_content key has a different name.
proc ::auto_comment::openaiStreamText {raw} {
    set text ""
    foreach line [split $raw "\n"] {
        set line [string trimright $line "\r"]
        if {![regexp -nocase {^data:\s*(.*)$} $line -> payload]} { continue }
        set payload [string trim $payload]
        if {$payload eq "" || $payload eq "\[DONE\]"} { continue }
        append text [::auto_comment::jsonGetString $payload content]
    }
    return $text
}

# ::auto_comment::openaiStreamReasoning
#   The thinking text from an OpenAI-compatible SSE stream: the concatenation of
#   choices[0].delta.reasoning_content, the field the Phoenix Grove docs name
#   (the DeepSeek convention). It is not the answer - that is delta.content - but
#   it is what the reader watches while the model works, and the answer written
#   into the game never contains it.
proc ::auto_comment::openaiStreamReasoning {raw} {
    set text ""
    foreach line [split $raw "\n"] {
        set line [string trimright $line "\r"]
        if {![regexp -nocase {^data:\s*(.*)$} $line -> payload]} { continue }
        set payload [string trim $payload]
        if {$payload eq "" || $payload eq "\[DONE\]"} { continue }
        append text [::auto_comment::jsonGetString $payload reasoning_content]
    }
    return $text
}

# ::auto_comment::ollamaStreamText
#   The answer text from Ollama's newline-delimited chat stream:
#   message.content from each line. message.thinking is a separate field and is
#   ignored, though its bytes counted for the idle timer on the way in.
proc ::auto_comment::ollamaStreamText {raw} {
    set text ""
    foreach line [split $raw "\n"] {
        set line [string trim $line]
        if {$line eq ""} { continue }
        append text [::auto_comment::jsonGetString $line content]
    }
    return $text
}

# ::auto_comment::ollamaStreamReasoning
#   The thinking text from Ollama's newline-delimited chat stream: message.thinking
#   from each line (the native API's own field for it). Ollama's protocol is the
#   one place a transport advertises this separately from the answer.
proc ::auto_comment::ollamaStreamReasoning {raw} {
    set text ""
    foreach line [split $raw "\n"] {
        set line [string trim $line]
        if {$line eq ""} { continue }
        append text [::auto_comment::jsonGetString $line thinking]
    }
    return $text
}

# ::auto_comment::geminiStreamText
#   The answer text from a Gemini SSE stream (streamGenerateContent?alt=sse):
#   candidates[].content.parts[].text, with any part marked thought:true left
#   out. Thought text is not an answer; its bytes still counted for the idle
#   timer because the transport saw them arrive.
proc ::auto_comment::geminiStreamText {raw} {
    set text ""
    foreach line [split $raw "\n"] {
        set line [string trimright $line "\r"]
        if {![regexp -nocase {^data:\s*(.*)$} $line -> payload]} { continue }
        set payload [string trim $payload]
        if {$payload eq "" || $payload eq "\[DONE\]"} { continue }
        append text [::auto_comment::geminiPartsText $payload]
    }
    return $text
}

# ::auto_comment::geminiStreamReasoning
#   The thinking text from a Gemini SSE stream: the parts marked thought:true
#   (includeThoughts asks for them), which geminiPartsText leaves out of the
#   answer.
proc ::auto_comment::geminiStreamReasoning {raw} {
    set text ""
    foreach line [split $raw "\n"] {
        set line [string trimright $line "\r"]
        if {![regexp -nocase {^data:\s*(.*)$} $line -> payload]} { continue }
        set payload [string trim $payload]
        if {$payload eq "" || $payload eq "\[DONE\]"} { continue }
        append text [::auto_comment::geminiPartsText $payload 1]
    }
    return $text
}

# ::auto_comment::jsonValueAt
#   The balanced JSON value starting at the '[' or '{' at index `at` in `text`,
#   or "" when it is not closed. Brackets inside strings are skipped, so a
#   model's text containing "]}" does not end a parts array early.
proc ::auto_comment::jsonValueAt {text at} {
    set n [string length $text]
    if {$at < 0 || $at >= $n} { return "" }
    set open [string index $text $at]
    if {$open ne "\{" && $open ne "\["} { return "" }
    set close [expr {$open eq "\{" ? "\}" : "\]"}]
    set depth 0
    set inStr 0
    set esc 0
    for {set i $at} {$i < $n} {incr i} {
        set c [string index $text $i]
        if {$inStr} {
            if {$esc} { set esc 0 } elseif {$c eq "\\"} { set esc 1 } elseif {$c eq "\""} { set inStr 0 }
            continue
        }
        if {$c eq "\""} { set inStr 1 ; continue }
        if {$c eq $open} {
            incr depth
        } elseif {$c eq $close} {
            incr depth -1
            if {$depth == 0} { return [string range $text $at $i] }
        }
    }
    return ""
}

# ::auto_comment::geminiPartsText
#   The answer text of one Gemini response object: every text part not marked
#   thought:true. Each part is read on its own so the flag is matched inside
#   that part's braces whatever order the fields arrive in.
proc ::auto_comment::geminiPartsText {payload {thought 0}} {
    set out ""
    set pos 0
    while {[regexp -indices -start $pos {"parts"\s*:\s*\[} $payload m]} {
        set at [lindex $m 1]
        set raw [::auto_comment::jsonValueAt $payload $at]
        if {$raw eq ""} { break }
        set inner [string range $raw 1 end-1]
        set p 0
        while {[set ob [string first "\{" $inner $p]] >= 0} {
            set part [::auto_comment::jsonValueAt $inner $ob]
            if {$part eq ""} { break }
            set p [expr {$ob + [string length $part]}]
            set isThought [regexp {"thought"\s*:\s*true} $part]
            if {($thought && !$isThought) || (!$thought && $isThought)} { continue }
            if {[regexp {"text"\s*:\s*"((?:[^"\\]|\\.)*)"} $part -> piece]} {
                append out [::auto_comment::unescapeJson $piece]
            }
        }
        set pos [expr {$at + [string length $raw]}]
    }
    return $out
}

proc ::auto_comment::extractOpenAIChoice {raw} {
    if {![regexp {"choices"\s*:\s*\[} $raw]} { return "" }
    return [::auto_comment::jsonGetString $raw content]
}

proc ::auto_comment::extractOllamaMessage {raw} {
    if {[string first "\"message\"" $raw] < 0} { return "" }
    return [::auto_comment::jsonGetString $raw content]
}

# ::auto_comment::unescapeJson
#   Minimal JSON string decoder: the escapes a chat reply actually contains.
#   subst does the work in one pass. A string map in front of it would have to
#   key on the already-decoded forms, and did: a content of C:\new matched a
#   "backslash backslash n" key and became a newline, and two literal
#   backslashes collapsed into one. Decode each escape exactly once.
proc ::auto_comment::unescapeJson {text} {
    return [subst -nocommands -novariables $text]
}

# ::auto_comment::replyError
#   The message inside an API error response, or "" when the body is not one.
#   OpenAI-compatible endpoints put the text in error.message; the OpenCode
#   gateway wraps the same object one level deeper, and a few endpoints answer
#   with a bare string. The text is what the user needs: a missing key, a model
#   that is on another API, an unpaid plan.
proc ::auto_comment::replyError {raw} {
    if {[regexp {"error"\s*:\s*\{} $raw]} {
        if {[regexp {"message"\s*:\s*"((?:[^"\\]|\\.)*)"} $raw -> msg]} {
            return [::auto_comment::unescapeJson $msg]
        }
        return "API error: [string range [string trim $raw] 0 300]"
    }
    if {[regexp {"error"\s*:\s*"((?:[^"\\]|\\.)*)"} $raw -> msg]} {
        return [::auto_comment::unescapeJson $msg]
    }
    return ""
}

# ::auto_comment::readAndDelete
#   The contents of a scratch file, removed as it is read. "" when it is gone.
proc ::auto_comment::readAndDelete {path} {
    if {![file exists $path]} { return "" }
    # Read as bytes and decode as UTF-8: a model's prose is UTF-8 on the wire, and
    # the default system encoding on Windows is a legacy code page, so a reply
    # read as text turned an em dash into three characters ("â€""). The body of an
    # error message goes through here too, so this is the one decode for both.
    set text ""
    if {![catch {set fd [open $path rb]}]} {
        catch { set text [read $fd] }
        catch { close $fd }
        catch { set text [encoding convertfrom utf-8 $text] }
    }
    catch { file delete -force $path }
    return $text
}

# ::auto_comment::replyFailure
#   The "ERROR:" line for a response that cannot be read as a chat reply, or
#   "" when the body should be parsed for text. The status is what separates a
#   wrong URL from a wrong model, so it is reported instead of guessed at.
proc ::auto_comment::replyFailure {status body authSent} {
    if {[regexp {^3[0-9][0-9]$} $status]} {
        # curl was told to follow redirects, so this is a redirect it would not
        # take (a method change it could not make, or a loop).
        return "ERROR: the endpoint redirected (HTTP $status) instead of answering: use the URL it points at, usually the https form"
    }
    set err [::auto_comment::replyError $body]
    if {[regexp {^5[0-9][0-9]$} $status]} {
        # A 5xx is the gateway failing, not the endpoint answering: the provider's
        # own words used to replace the status ("ERROR: The request could not be
        # completed. Please try again."), which named neither the status nor the
        # class, and left a caller unable to tell a failed upstream from a refused
        # key. The status leads and the provider's words follow it when it gave
        # any.
        set detail [expr {$err ne "" ? $err : [string trim $body]}]
        if {$detail eq ""} {
            return "ERROR: the endpoint answered HTTP $status with an empty body"
        }
        return "ERROR: the endpoint answered HTTP $status: [string range $detail 0 300]"
    }
    if {$err ne ""} {
        # A 401/403 on a request that carried no key is not a bad key: the key
        # was never sent. Saying so saves a round trip through the settings.
        if {!$authSent && $status in {401 403}} { append err " (no API key was sent)" }
        return "ERROR: $err"
    }
    if {[regexp {^[45][0-9][0-9]$} $status]} {
        return "ERROR: the endpoint answered HTTP $status: [string range [string trim $body] 0 200]"
    }
    return ""
}

# ::auto_comment::emptyReplyError
#   Why a response held no text. An empty 301 body used to be reported as "the
#   endpoint returned no text (check the model name)", which sent the user to
#   the model name for a URL mistake: a base typed as "http://host/v1" answers
#   301 with no body at all.
proc ::auto_comment::emptyReplyError {status body} {
    set body [string trim $body]
    if {[regexp {^3[0-9][0-9]$} $status]} {
        return "the endpoint redirected (HTTP $status) instead of answering: use the URL it points at, usually the https form"
    }
    if {$body eq ""} {
        if {$status eq "" || $status eq "000"} {
            return "the endpoint answered nothing (no HTTP status): check the endpoint URL"
        }
        return "the endpoint answered HTTP $status with an empty body"
    }
    # A reply cut off at the token limit is not a model-name problem, and the
    # native channel can produce exactly that: a reasoning model that spends its
    # options.num_predict on thinking answers with message.content empty and
    # done_reason "length". Saying "check the model name" there would repeat the
    # misdirection this transport exists to remove.
    if {[regexp {"(?:done_reason|finish_reason)"\s*:\s*"length"} $body]} {
        return "the model used its whole output budget before writing an answer (the reply was cut off): raise the token limit or pick a model that does not think first"
    }
    if {![regexp {"choices"\s*:} $body] && ![regexp {"message"\s*:} $body]} {
        return "the endpoint answered HTTP $status with something that is not a chat reply: [string range $body 0 200]"
    }
    return "the endpoint returned no text (check the model name)"
}

# ::auto_comment::query
#   The BLOCKING transport: it runs curl with exec, so the caller waits for the
#   model. Every provider's request shape is built here or beside it, and the
#   reply comes back as the assistant text, or as a string starting with
#   "ERROR:" that the caller shows to the user. "none" is a refusal, not a
#   failure: nothing is sent, and the caller is expected to have offered the
#   user a way to turn the coach on.
#
#   Nothing that runs on the Tk event loop may call this. A review asks up to
#   fourteen questions per game, and each one here would freeze the board, the
#   status line and Cancel for the length of the request - up to the request
#   ceiling and the idle timeout. Under Tk the call is ::auto_comment::queryAsync (same spec, reply
#   read by fileevent, cancellable), and the review's own seam is the queue,
#   ::reviewprose, which is the only thing the review path calls:
#   tests/tcl/review_loop.tcl holds both halves of that rule. The caller left
#   here is the one with no loop to block: a tclsh harness,
#   tests/tcl/auto_comment_provider.tcl, which pins the refusal path.
proc ::auto_comment::query {prompt {maxTokens 300}} {
    switch -- $::auto_comment::provider {
        none     { return "ERROR: no model selected (open Game Comment and press Settings...)" }
        gemini   { return [::auto_comment::queryGemini $prompt] }
        deepseek { return [::auto_comment::queryDeepSeek $prompt] }
        local -
        ollama -
        openai -
        opencode -
        pgs { return [::auto_comment::queryChat $prompt $maxTokens] }
    }
    return "ERROR: unknown provider: $::auto_comment::provider"
}

# ::auto_comment::post303Flag
#   --post303 exists only since curl 7.70, and an unknown option makes curl
#   refuse the whole command line before it sends anything: a 7.55 system curl
#   would fail every request, redirect or not. Probe once and offer the flag
#   only where it exists; on an older curl a 303 is followed as a GET, which is
#   what the status means.
proc ::auto_comment::post303Flag {} {
    if {![info exists ::auto_comment::post303]} {
        set ::auto_comment::post303 ""
        if {![catch {exec curl --version} out]} {
            if {[regexp {curl (\d+)\.(\d+)} $out -> major minor] \
                    && [package vcompare "$major.$minor" "7.70"] >= 0} {
                set ::auto_comment::post303 --post303
            }
        }
    }
    return $::auto_comment::post303
}

# ::auto_comment::chatSpec
#   The request one generic chat call needs: the curl argv, the three files and
#   the auth file. Shared by the blocking and the asynchronous transports so the
#   two cannot drift in their endpoints, headers or redirect rules.
#
#   timeout is the whole request's ceiling in seconds (0 = no limit); "" takes
#   the Total time limit setting. idle is the reply timeout in seconds (0 = off);
#   "" takes the Give up after no reply for setting.
#
#   stream asks for the reply on stdout, its header block in a dump file: the
#   asynchronous transport reads the answer while curl is still writing it, and
#   without -w there the status code would be mixed into the body. The blocking
#   path keeps -o and the status on stdout, which is the shape it reads.
proc ::auto_comment::chatSpec {prompt {maxTokens 300} {timeout ""} {needCurl -1} {idle ""} {stream 0} {messages ""} {effortOverride ""}} {
    if {$timeout eq ""} { set timeout [::auto_comment::requestCeilingValue] }
    if {$idle eq ""} { set idle [::auto_comment::idleTimeoutSeconds] }
    set reason [::auto_comment::providerReady]
    if {$reason ne ""} { return [dict create error "ERROR: $reason"] }
    # Only the OpenAI-compatible channel sends a user key to a user-typed URL.
    # Gating on the provider keeps unrelated saved settings from rejecting a
    # local request the user never pointed at that endpoint.
    if {$::auto_comment::provider eq "openai"} {
        set refuse [::auto_comment::cleartextKeyError $::auto_comment::openaiUrl $::auto_comment::openaiKey]
        if {$refuse ne ""} { return [dict create error "ERROR: $refuse"] }
    }
    set url [::auto_comment::chatEndpoint]
    set body [::auto_comment::chatBody $prompt $maxTokens $messages $effortOverride]
    # The same request the curl argv below builds, in the shape the native
    # transport takes: one description, two ways to send it. The key rides in a
    # header here rather than in a curl config file, and that is the point of the
    # native path - no process, so no argv and no config file either.
    set headers [list "Content-Type: application/json"]
    set authHeader [::auto_comment::chatAuth]
    if {$authHeader ne ""} { lappend headers $authHeader }

    if {[catch {set tmpfile [::auto_comment::writeRequestFile $body chat]} err]} {
        return [dict create error "ERROR: cannot write the request: $err"]
    }
    # The reply goes to its own file, so curl's stdout carries nothing but the
    # status code. Without it a 301 from "http://host/v1" arrived as an empty
    # body and was reported as "the endpoint returned no text (check the model
    # name)" - the model name had nothing to do with it. A streamed request puts
    # the reply on stdout instead and dumps the header block here, so the status
    # is still known and the answer can be read as it arrives.
    set replyfile ""
    set headfile ""
    if {$stream} {
        if {[catch {set headfile [::auto_comment::writeRequestFile "" head]} err]} {
            catch {file delete -force $tmpfile}
            return [dict create error "ERROR: cannot write the request: $err"]
        }
    } elseif {[catch {set replyfile [::auto_comment::writeRequestFile "" reply]} err]} {
        catch {file delete -force $tmpfile}
        return [dict create error "ERROR: cannot write the request: $err"]
    }

    # curl's own complaint goes to its own file, and it is named in the argv
    # rather than left to the caller's stderr: under Tk the child has no console,
    # so an un-captured stderr is a reason nobody ever sees - which is how a
    # failed request came to be reported as "the endpoint answered nothing (no
    # HTTP status): check the endpoint URL" while the URL was fine.
    if {[catch {set errfile [::auto_comment::writeRequestFile "" err]} err]} {
        catch {file delete -force $tmpfile}
        catch {file delete -force $replyfile}
        catch {file delete -force $headfile}
        return [dict create error "ERROR: cannot write the request: $err"]
    }

    # -L follows a redirect and --post30x keeps the POST body across it: a base
    # typed without the https scheme answers 301, and without these the request
    # arrived as a GET with no prompt.
    #
    # -sS is silent progress but still prints curl's own complaint, which goes to
    # a file of its own: merging it into stdout (2>@1) mixed it into the status
    # code, and plain -s swallowed it, which is why every transport failure used
    # to read "network error or timeout" and nothing else.
    set outArgs [expr {$stream \
        ? [list -D $headfile --data-binary @$tmpfile --stderr $errfile] \
        : [list -o $replyfile -w {%{http_code}} --data-binary @$tmpfile --stderr $errfile]}]
    set args [list curl -sS -N -L --post301 --post302 {*}[::auto_comment::post303Flag] \
        --connect-timeout 15 {*}[::auto_comment::timeoutArgs $timeout $idle] \
        -H {Content-Type: application/json} -X POST {*}$outArgs]
    # A redirect must not downgrade an encrypted request: -L resends the prompt
    # body, and curl follows https -> http by default. An http base is already in
    # clear text, so it keeps the default and a LAN server that redirects within
    # http still works.
    if {[regexp -nocase {^https://} $url]} { lappend args --proto-redir =https }
    set authfile ""
    set auth [::auto_comment::chatAuth]
    if {$auth ne ""} {
        # Only the curl run needs this file. The native transport sends the header
        # from memory, so writing the key to disk for it would be a secret on the
        # disk for nothing. `needCurl` says which will send it: -1 asks the build,
        # and the blocking path answers 1 because it always runs curl.
        set wantsCurl $needCurl
        if {$wantsCurl < 0} {
            set wantsCurl [expr {[llength [info commands sc_httpPost]] == 0}]
        }
        if {$wantsCurl} {
            if {[catch {set authfile [::auto_comment::writeCurlConfig $auth]} err]} {
                catch {file delete -force $tmpfile}
                catch {file delete -force $replyfile}
                catch {file delete -force $headfile}
                catch {file delete -force $errfile}
                return [dict create error "ERROR: cannot write the request: $err"]
            }
            lappend args --config $authfile
        }
    }
    lappend args $url
    set spec [dict create args $args tmpfile $tmpfile errfile $errfile authfile $authfile \
        url $url headers $headers body $body timeout $timeout idle $idle]
    if {$stream} {
        dict set spec headfile $headfile
    } else {
        dict set spec replyfile $replyfile
    }
    return $spec
}

# The two files a request leaves behind that are not read afterwards: the request
# body and the auth header. The reply and error files are read (and deleted) by
# the caller, so they must survive this. The header dump goes here too: a caller
# that reads the status from it does so before calling this (::auto_comment::asyncRead
# reads it first), so removing it here only matters for a request that is
# abandoned.
proc ::auto_comment::chatCleanup {spec} {
    catch { file delete -force [dict get $spec tmpfile] }
    catch { file delete -force [dict get $spec authfile] }
    catch {
        if {[dict exists $spec headfile]} {
            file delete -force [dict get $spec headfile]
        }
    }
    return
}

# ::auto_comment::queryChat
#   The transport for both generic providers: one request shape per provider,
#   written to a temp file and handed to curl, exactly like the native DeepSeek
#   path so Windows (curl.exe) and Unix behave the same. Blocking: see
#   ::auto_comment::queryAsync for the same request on the event loop.
proc ::auto_comment::queryChat {prompt {maxTokens 300}} {
    set spec [::auto_comment::chatSpec $prompt $maxTokens [::auto_comment::requestCeilingValue] 1]
    if {[dict exists $spec error]} { return [dict get $spec error] }
    set args [dict get $spec args]
    set replyfile [dict get $spec replyfile]
    set errfile [dict get $spec errfile]

    set result ""
    set ok 0
    if {![catch {exec {*}$args 2> $errfile} result]} { set ok 1 }
    ::auto_comment::chatCleanup $spec

    set raw [::auto_comment::readAndDelete $replyfile]
    set reason [string trim [::auto_comment::readAndDelete $errfile]]
    set reason [::auto_comment::curlTimeoutReason $reason [dict get $spec idle]]
    # stdout is the status code and nothing else; a failed transfer reports 000
    # there and explains itself in $reason.
    set status ""
    regexp {^([0-9]{3})} [string trim $result] -> status

    if {!$ok} {
        # A redirect loop is an exit code, not an empty body: name it as the
        # redirect it is before falling back to curl's own words.
        set failure [::auto_comment::replyFailure $status $raw [expr {[dict get $spec authfile] ne ""}]]
        if {$failure ne ""} { return $failure }
        if {$reason eq ""} { set reason "curl exited without a message" }
        return "ERROR: request failed: $reason"
    }
    set failure [::auto_comment::replyFailure $status $raw [expr {[dict get $spec authfile] ne ""}]]
    if {$failure ne ""} { return $failure }
    set streamErr [::auto_comment::streamError $raw]
    if {$streamErr ne ""} { return $streamErr }
    set text [::auto_comment::finishReply $raw]
    ::auto_comment::noteCut $raw
    if {$text eq ""} {
        return "ERROR: [::auto_comment::emptyReplyError $status $raw]"
    }
    return $text
}

# Whether the last reply this transport delivered was cut off at its token
# limit. The text alone cannot say so: a model that runs out of budget in the
# middle of a sentence still returns a choice with a content string, and it
# reads exactly like a short answer. A caller that asks one question at a time -
# the review's prose queue - reads this from inside the callback it has just
# been handed; anything else must not rely on it, because a later request
# overwrites it.
variable ::auto_comment::cutOff 0

# Note, from a raw response, whether it announced that it stopped at the limit:
# OpenAI-compatible channels say finish_reason "length", Ollama done_reason
# "length", Gemini finishReason "MAX_TOKENS".
proc ::auto_comment::noteCut {raw} {
    variable ::auto_comment::cutOff
    set cutOff 0
    if {[regexp {"(?:done_reason|finish_reason)"\s*:\s*"length"} $raw]} {
        set cutOff 1
    }
    if {[regexp {"finishReason"\s*:\s*"MAX_TOKENS"} $raw]} {
        set cutOff 1
    }
    return $cutOff
}

namespace eval ::auto_comment {
    # How often a streamed reply may reach a progress command: at most once per
    # tick, or sooner when the answer has grown by STREAM_CHARS since the last
    # call. The completion call is never skipped. These pace the view only; they
    # bound nothing the model may write.
    variable STREAM_TICK 150
    variable STREAM_CHARS 200
}

# ::auto_comment::streamLiveText
#   What a reader is shown of a streamed body read so far: a dict with `answer`
#   (what the reply will say once it lands) and `thinking` (the model's own
#   reasoning stream: reasoning_content, message.thinking or Gemini's thought
#   parts). A body that is not a stream yet (a half line, a plain JSON object)
#   answers both empty rather than a guess. The finished body is parsed again by
#   ::auto_comment::finishReply on completion, and the thinking never reaches it.
proc ::auto_comment::streamLiveText {raw} {
    if {$raw eq ""} { return [dict create answer "" thinking ""] }
    switch -- [::auto_comment::streamKind $raw] {
        sse {
            set answer [::auto_comment::openaiStreamText $raw]
            set thinking [::auto_comment::openaiStreamReasoning $raw]
            if {$answer eq "" && $thinking eq ""} {
                set answer [::auto_comment::geminiStreamText $raw]
                set thinking [::auto_comment::geminiStreamReasoning $raw]
            }
            return [dict create answer $answer thinking $thinking]
        }
        ndjson {
            return [dict create answer [::auto_comment::ollamaStreamText $raw] \
                thinking [::auto_comment::ollamaStreamReasoning $raw]]
        }
    }
    # Ollama's first chunk can arrive before its done flag, so the body is not
    # classifiable yet: its message.content/thinking are still the reply.
    if {[regexp {"message"\s*:\s*\{} $raw]} {
        return [dict create answer [::auto_comment::ollamaStreamText $raw] \
            thinking [::auto_comment::ollamaStreamReasoning $raw]]
    }
    return [dict create answer "" thinking ""]
}

# ::auto_comment::streamAnswerText
#   The answer alone from streamLiveText: what a reply will say, without the
#   model's thinking.
proc ::auto_comment::streamAnswerText {raw} {
    return [dict get [::auto_comment::streamLiveText $raw] answer]
}

# ::auto_comment::statusFromHead
#   The HTTP status of the last response in a curl header dump (-D), or 000 when
#   the dump has none - a request that never got an answer. A followed redirect
#   leaves a block per hop in that file, and it is the final block that answered.
proc ::auto_comment::statusFromHead {text} {
    set status ""
    foreach line [split $text "\n"] {
        set line [string trimright $line "\r"]
        if {[regexp {^HTTP/[0-9.]+[ \t]+([0-9]{3})} $line -> code]} { set status $code }
    }
    if {$status eq ""} { set status 000 }
    return $status
}

# ::auto_comment::tellProgress
#   Hand the answer and the thinking read so far to a request's progress command,
#   if it has one: {*}$progress <answer> <thinking>. A progress command is a
#   reader's view of a reply, so one that raises must not take the request down
#   with it.
proc ::auto_comment::tellProgress {progress text {thinking ""}} {
    if {$progress eq ""} { return }
    catch { {*}$progress $text $thinking }
    return
}

# ::auto_comment::streamLineText
#   What one complete line of a streamed body carries: a dict with `answer` and
#   `thinking`. Every shape the transport accepts is one line per event (SSE
#   `data:` lines for OpenAI-compatible, Gemini and DeepSeek; NDJSON for
#   Ollama), so a live view can be built by reading each line exactly once as it
#   arrives instead of re-reading the whole body on every tick - a reasoning
#   model's thinking can run to hundreds of kilobytes, and re-parsing all of it
#   per tick is quadratic work on the Tk thread. A partial line is the caller's
#   to buffer: only whole lines are handed here.
proc ::auto_comment::streamLineText {line} {
    set line [string trimright $line "\r"]
    set trimmed [string trim $line]
    if {$trimmed eq ""} { return [dict create answer "" thinking ""] }
    if {[regexp -nocase {^data:\s*(.*)$} $trimmed -> payload]} {
        set payload [string trim $payload]
        if {$payload eq "" || $payload eq "\[DONE\]"} {
            return [dict create answer "" thinking ""]
        }
        if {[string first "\"candidates\"" $payload] >= 0} {
            return [dict create answer [::auto_comment::geminiPartsText $payload] \
                thinking [::auto_comment::geminiPartsText $payload 1]]
        }
        set answer [::auto_comment::jsonGetString $payload content]
        set thinking [::auto_comment::jsonGetString $payload reasoning_content]
        return [dict create answer $answer thinking $thinking]
    }
    if {[string first "\"message\"" $trimmed] >= 0} {
        set answer [::auto_comment::jsonGetString $trimmed content]
        set thinking [::auto_comment::jsonGetString $trimmed thinking]
        return [dict create answer $answer thinking $thinking]
    }
    return [dict create answer "" thinking ""]
}

# ::auto_comment::streamProgress
#   Report the answer and thinking read so far to the request's progress command,
#   when enough has arrived since the last call. Only the complete lines that
#   arrived since the last call are read, and the whole fields so far are passed
#   rather than a delta, so a view that missed a call still shows the right text.
#   The completion path calls the progress command itself with the finished
#   reply.
proc ::auto_comment::streamProgress {token} {
    if {![info exists ::auto_comment::async($token)]} { return }
    set st $::auto_comment::async($token)
    set progress [dict get $st progress]
    if {$progress eq ""} { return }
    set raw [dict get $st out]
    set now [clock milliseconds]
    set off 0
    catch { set off [dict get $st scanned] }
    # The gate comes before the parse: a fast stream would otherwise read the
    # new lines for every chunk it delivered and show nothing new.
    if {$now - [dict get $st shownAt] < $::auto_comment::STREAM_TICK \
            && [string length $raw] - $off < $::auto_comment::STREAM_CHARS} {
        return
    }
    # Read only the complete lines that arrived since the last call; a partial
    # line stays in `out` until its newline does. This is what keeps a long
    # thinking stream linear in its own length.
    set upto [expr {[string last "\n" $raw] + 1}]
    if {$upto > $off} {
        set block [string range $raw $off [expr {$upto - 1}]]
        set ans ""
        catch { set ans [dict get $st liveAnswer] }
        set think ""
        catch { set think [dict get $st liveThink] }
        foreach line [split $block "\n"] {
            set pieces [::auto_comment::streamLineText $line]
            set a [dict get $pieces answer]
            set t [dict get $pieces thinking]
            if {$a ne ""} { append ans $a }
            if {$t ne ""} { append think $t }
        }
        dict set st liveAnswer $ans
        dict set st liveThink $think
        dict set st scanned $upto
    }
    set text ""
    catch { set text [dict get $st liveAnswer] }
    set thinking ""
    catch { set thinking [dict get $st liveThink] }
    # A continuation turn keeps the earlier turns' text in front of its own.
    set preA ""
    catch { set preA [dict get $st prefixAnswer] }
    set preT ""
    catch { set preT [dict get $st prefixThink] }
    set text "$preA$text"
    set thinking "$preT$thinking"
    set last [dict get $st shown]
    set lastThink ""
    catch { set lastThink [dict get $st shownThink] }
    # Either stream growing is news: the thinking arrives first on a reasoning
    # model, and the reader watches it before the answer exists at all.
    if {($text eq $last && $thinking eq $lastThink) || ($text eq "" && $thinking eq "")} {
        set ::auto_comment::async($token) $st
        return
    }
    if {[string length $text] - [string length $last] < $::auto_comment::STREAM_CHARS \
            && [string length $thinking] - [string length $lastThink] < $::auto_comment::STREAM_CHARS \
            && $now - [dict get $st shownAt] < $::auto_comment::STREAM_TICK} {
        set ::auto_comment::async($token) $st
        return
    }
    dict set st shown $text
    dict set st shownThink $thinking
    dict set st shownAt $now
    set ::auto_comment::async($token) $st
    ::auto_comment::tellProgress $progress $text $thinking
    return
}

# ::auto_comment::finishReply
#   Turn a raw response into the text a caller writes: extract it, then apply the
#   same normalisation the native providers use. The prompt asks for plain text;
#   a model that ignores that must not be able to put "nf3" or "**bold**" into
#   the PGN.
proc ::auto_comment::finishReply {raw} {
    return [string trim [::auto_comment::cleanupText [::auto_comment::replyText $raw]]]
}

# ::auto_comment::asyncSpec
#   The spec and parser for one request on the selected provider. messages, when
#   non-empty, is a continuation turn's conversation; effortOverride replaces the
#   configured effort for that turn.
proc ::auto_comment::asyncSpec {prompt maxTokens ceiling idle messages effortOverride} {
    switch -- $::auto_comment::provider {
        gemini {
            return [list [::auto_comment::geminiSpec $prompt $ceiling $idle $messages] \
                ::auto_comment::geminiText]
        }
        deepseek {
            return [list [::auto_comment::deepseekSpec $prompt $ceiling $idle $messages $effortOverride] \
                ::auto_comment::deepseekText]
        }
        default {
            # The transport decides whether a key file is needed, and it is the
            # fourth argument: the timeout cannot be skipped, so it is named.
            set wantsCurl [expr {[llength [info commands sc_httpPost]] == 0}]
            return [list [::auto_comment::chatSpec $prompt $maxTokens $ceiling $wantsCurl $idle 1 \
                $messages $effortOverride] ""]
        }
    }
}

# ::auto_comment::asyncSpecFor snap prompt maxTokens ceiling idle messages effortOverride
#   Build a request spec from the provider configuration captured when the chain
#   started, not from whatever the live settings say now: a continuation turn
#   must keep talking to the same endpoint and model with the same key even if
#   Review Settings is edited while the reply is still running. The live values
#   are put back immediately after the spec is built, so this is invisible to the
#   rest of the application.
proc ::auto_comment::asyncSpecFor {snap prompt maxTokens ceiling idle messages effortOverride} {
    set saved [::auto_comment::settingsSnapshot]
    if {[llength $snap]} { ::auto_comment::settingsRestore $snap }
    set code [catch {
        ::auto_comment::asyncSpec $prompt $maxTokens $ceiling $idle $messages $effortOverride
    } res opts]
    if {[llength $saved]} { ::auto_comment::settingsRestore $saved }
    return -options $opts $res
}

# ::auto_comment::queryAsync
#   Ask the selected provider without blocking the event loop.
#
#   The reply streams, and a reply that ends at its output limit
#   (finish_reason/done_reason "length", Gemini MAX_TOKENS) is continued
#   automatically instead of being handed over as a stump or an empty error:
#
#     * answer text arrived and the endpoint says it stopped at the limit: the
#       next request continues that assistant turn ("Continue exactly where you
#       left off") and its text is stitched on;
#     * no answer text arrived but the model's thinking did: the thinking is
#       handed back as the assistant turn and the model is asked to write the
#       final answer only, with the thinking turned off on Phoenix Grove for
#       that turn (its docs offer none where the model supports it; measured on
#       hy4 it answers at once instead of re-thinking);
#     * neither arrived: the old empty-reply error.
#
#   Continuation repeats while the endpoint keeps reporting the limit and each
#   turn adds text; the user's total time limit, when set, bounds the whole
#   chain. One token stands for the chain: cancelAsync on it stops whichever
#   request is in flight. progress still sees one growing answer and one
#   thinking field, with the earlier turns' text in front.
proc ::auto_comment::queryAsync {prompt {maxTokens 300} callback {timeout ""} {progress ""}} {
    set why ""
    catch { set why [::auto_comment::providerReady] }
    if {$why ne ""} {
        after 0 [list {*}$callback "ERROR: $why"]
        return ""
    }
    # The ceiling is the setting unless the caller named one; the reply timeout
    # is always the setting - it is what makes "no limit" safe. The provider
    # configuration is captured here so every continuation turn uses it.
    set ceiling [expr {$timeout eq "" ? [::auto_comment::requestCeilingValue] : $timeout}]
    set idle [::auto_comment::idleTimeoutSeconds]
    set snap [::auto_comment::settingsSnapshot]
    lassign [::auto_comment::asyncSpec $prompt $maxTokens $ceiling $idle "" ""] spec parser
    if {[dict exists $spec error]} {
        after 0 [list {*}$callback [dict get $spec error]]
        return ""
    }
    if {![info exists ::auto_comment::asyncSeq]} { set ::auto_comment::asyncSeq 0 }
    incr ::auto_comment::asyncSeq
    set token "async$::auto_comment::asyncSeq"
    set ::auto_comment::async($token) [dict create \
        spec {} callback $callback parser $parser progress $progress \
        cont [dict create prompt $prompt maxTokens $maxTokens ceiling $ceiling idle $idle \
            snap $snap answer "" think "" stage initial started [clock seconds] rawAccum 0] \
        out "" shown "" shownThink "" shownAt 0 scanned 0 liveAnswer "" liveThink "" \
        prefixAnswer "" prefixThink "" chan "" native 0 idleTimer ""]
    set failed [::auto_comment::launchTurn $token $spec]
    if {$failed ne ""} {
        catch { unset ::auto_comment::async($token) }
        after 0 [list {*}$callback "ERROR: $failed"]
        return ""
    }
    # The view opens before the first word can arrive, and on the loop like every
    # other call, so a caller can still set its state up after asking.
    if {$progress ne ""} { after 0 [list {*}$progress "" ""] }
    return $token
}

# ::auto_comment::launchTurn
#   Start one request (the first turn or a continuation) for the chain behind
#   token: the native sc_httpPost worker when the build has it, else a curl pipe.
#   Returns "" when it started, or the reason it could not. On a continuation
#   the accumulated answer and thinking are kept as progress prefixes, so the
#   view keeps the earlier turns in front of the new one.
proc ::auto_comment::launchTurn {token spec} {
    set st $::auto_comment::async($token)
    set cont [dict get $st cont]
    set preA ""
    catch { set preA [dict get $cont answer] }
    set preT ""
    catch { set preT [dict get $cont think] }
    dict set st spec $spec
    dict set st out ""
    dict set st scanned 0
    dict set st liveAnswer ""
    dict set st liveThink ""
    dict set st shown ""
    dict set st shownThink ""
    dict set st shownAt 0
    dict set st prefixAnswer $preA
    dict set st prefixThink $preT
    dict set st chan ""
    dict set st native 0
    dict set st idleTimer ""
    set idle 0
    catch { set idle [dict get $spec idle] }
    dict set st idle $idle
    set ::auto_comment::async($token) $st
    set progress [dict get $st progress]
    if {[dict exists $spec url] && [llength [info commands sc_httpPost]] > 0} {
        dict set st native 1
        set ::auto_comment::async($token) $st
        set onChunk ""
        if {$progress ne ""} { set onChunk [list ::auto_comment::nativeChunk $token] }
        if {[catch {
            sc_httpPost [dict get $spec url] [dict get $spec headers] \
                [dict get $spec body] [list ::auto_comment::nativeReply $token] \
                [dict get $spec timeout] [dict get $spec idle] $onChunk
        } err]} {
            ::auto_comment::chatCleanup $spec
            catch { file delete -force [dict get $spec replyfile] }
            catch { file delete -force [dict get $spec errfile] }
            return $err
        }
        return ""
    }
    set args [dict get $spec args]
    if {[catch {set chan [open [list | {*}$args] r]} err]} {
        ::auto_comment::chatCleanup $spec
        catch { file delete -force [dict get $spec replyfile] }
        catch { file delete -force [dict get $spec errfile] }
        return $err
    }
    # The child's output is UTF-8 whatever this system's default encoding is: a
    # native provider hands its whole reply over stdout, and reading it as a
    # legacy code page turned the model's punctuation into mojibake.
    fconfigure $chan -blocking 0 -buffering none -encoding utf-8
    dict set st chan $chan
    set ::auto_comment::async($token) $st
    fileevent $chan readable [list ::auto_comment::asyncRead $token]
    ::auto_comment::armIdleTimer $token
    return ""
}

# The two messages a continuation turn adds after the conversation so far.
# The answer continuation asks the model to pick up mid-sentence; the reasoning
# handback puts the model's own thinking in front of it and asks for the answer
# only, because the turn that was cut never wrote one.
proc ::auto_comment::continueAsk {kind} {
    if {$kind eq "reason"} {
        return "You ran out of output budget while reasoning. Continue from the reasoning above and write the final answer only, without repeating your reasoning."
    }
    return "Continue exactly where you left off. If the cut fell inside a word, write the rest of that word; if it fell between words, begin with a space. Do not repeat what you already wrote; write only the remaining text."
}

# The effort a continuation turn carries. On Phoenix Grove thinking is turned
# off: the reasoning is already in the conversation (or the text to finish is
# already half written), and asking the model to think again is how the budget
# was spent the first time. Other endpoints keep whatever the settings say -
# "none" is not a value every OpenAI-compatible server accepts. snap is the
# provider configuration captured when the chain started.
proc ::auto_comment::continuationEffort {{snap ""}} {
    set provider ""
    if {[llength $snap] && [dict exists $snap ::auto_comment::provider]} {
        set provider [dict get $snap ::auto_comment::provider]
    } elseif {[info exists ::auto_comment::provider]} {
        set provider $::auto_comment::provider
    }
    if {$provider eq "pgs"} {
        return "none"
    }
    return ""
}

# Stitch a continuation onto the text before it exactly as the endpoint wrote
# it. The boundary is the continuation turn's own: continueAsk asks the model
# to write the rest of a split word, or to begin with a space when the cut fell
# between words, so adding a separator here would corrupt a word split at its
# middle ("posi" + "tion" becoming "posi tion").
proc ::auto_comment::mergeAnswer {a b} {
    return "$a$b"
}

# The final text of an accumulated answer: while the turns carried raw stream
# text, the same cleanup the single-turn reply gets is applied once at the end;
# a fallback that only had already-cleaned segments is trimmed as it is.
proc ::auto_comment::chainFinalText {text rawAccum} {
    if {$text eq ""} { return "" }
    if {$rawAccum} { return [string trim [::auto_comment::cleanupText $text]] }
    return [string trim $text]
}

proc ::auto_comment::finishChain {token text think cut} {
    if {![info exists ::auto_comment::async($token)]} { return }
    set st $::auto_comment::async($token)
    unset ::auto_comment::async($token)
    set cont [dict get $st cont]
    ::auto_comment::setCut $cut
    ::auto_comment::handBack [dict get $st progress] [dict get $st callback] $text $think
    return
}

# Record whether the reply the caller is about to be handed stopped at its
# output limit (the same ::auto_comment::cutOff review_prose reads).
proc ::auto_comment::setCut {cut} {
    variable ::auto_comment::cutOff
    set cutOff [expr {$cut ? 1 : 0}]
    return
}

# A turn failed (transport error, HTTP error, unparseable reply). On a
# continuation, what had already arrived before the failure is kept and handed
# over as a cut reply; on the first turn the failure is the answer.
proc ::auto_comment::failTurn {token msg} {
    if {![info exists ::auto_comment::async($token)]} { return }
    set st $::auto_comment::async($token)
    set cont [dict get $st cont]
    set prevA [dict get $cont answer]
    set finalText [::auto_comment::chainFinalText $prevA [dict get $cont rawAccum]]
    if {$prevA ne "" && $finalText ne ""} {
        ::auto_comment::finishChain $token $finalText [dict get $cont think] 1
        return
    }
    ::auto_comment::finishChain $token $msg [dict get $cont think] 0
    return
}

# ::auto_comment::deliverTurn
#   One completed request turn: text is the cleaned answer (or ""), raw the
#   unprocessed answer text used to stitch a continuation (or ""), cut whether
#   the endpoint said it stopped at its output limit, body the raw response (for
#   the model's thinking), and errorText the message to hand over when no
#   answer exists. Decides, in order: stitch + continue on a cut with an answer;
#   hand the reasoning back on a cut that produced only thinking; finish with
#   the accumulated text or the error.
proc ::auto_comment::deliverTurn {token text raw cut body {errorText ""}} {
    if {![info exists ::auto_comment::async($token)]} { return }
    set st $::auto_comment::async($token)
    set cont [dict get $st cont]
    if {[string match "ERROR:*" $text]} {
        ::auto_comment::failTurn $token $text
        return
    }
    # The model's thinking this turn, whether or not a view watched it.
    set turnThink ""
    catch { set turnThink [dict get [::auto_comment::streamLiveText $body] thinking] }
    if {$turnThink eq ""} {
        set shownT ""
        catch { set shownT [dict get $st shownThink] }
        set preT ""
        catch { set preT [dict get $st prefixThink] }
        if {$preT ne "" && [string first $preT $shownT] == 0} {
            set turnThink [string range $shownT [string length $preT] end]
        } else {
            set turnThink $shownT
        }
    }
    set prevA [dict get $cont answer]
    set prevT [dict get $cont think]
    set stage [dict get $cont stage]
    set prevRaw [dict get $cont rawAccum]
    set allThink "$prevT$turnThink"

    set cleanedNow ""
    if {$raw ne ""} {
        set cleanedNow [string trim [::auto_comment::cleanupText $raw]]
    } else {
        set cleanedNow [string trim $text]
    }
    set newA $prevA
    set rawAccum $prevRaw
    set added 0
    if {$cleanedNow ne ""} {
        set seg [expr {$raw ne "" ? $raw : $text}]
        if {$prevA eq ""} {
            set newA $seg
            set rawAccum [expr {$raw ne "" ? 1 : 0}]
        } else {
            set newA [::auto_comment::mergeAnswer $prevA $seg]
            set rawAccum [expr {$prevRaw && $raw ne "" ? 1 : 0}]
        }
        set added [expr {$newA ne $prevA}]
    }

    if {$cut} {
        set want ""
        if {$added} {
            set want answer
        } elseif {$cleanedNow eq "" && $turnThink ne "" && $stage ne "reasoning"} {
            # Only thinking that arrived on THIS turn earns a handback: an
            # empty limit-cut turn after a previous thinking turn must stop and
            # hand over what already arrived, not ask the model again with the
            # same reasoning it already gave.
            set want reason
        }
        if {$want ne ""} {
            # The user's total time limit, when set, covers the whole chain.
            set turnTimeout 0
            set ceiling [dict get $cont ceiling]
            set ok 1
            if {$ceiling > 0} {
                set elapsed [expr {[clock seconds] - [dict get $cont started]}]
                set turnTimeout [expr {$ceiling - $elapsed}]
                if {$turnTimeout <= 0} { set ok 0 }
            }
            if {$ok} {
                if {$want eq "answer"} {
                    set msgs [list \
                        [dict create role user content [dict get $cont prompt]] \
                        [dict create role assistant content $newA] \
                        [dict create role user content [::auto_comment::continueAsk answer]]]
                    set newStage answer
                } else {
                    set msgs [list \
                        [dict create role user content [dict get $cont prompt]] \
                        [dict create role assistant content "\[My internal reasoning so far\]\n$allThink"] \
                        [dict create role user content [::auto_comment::continueAsk reason]]]
                    set newStage reasoning
                }
                dict set cont answer $newA
                dict set cont rawAccum $rawAccum
                dict set cont think $allThink
                dict set cont stage $newStage
                dict set st cont $cont
                set ::auto_comment::async($token) $st
                set snap ""
                catch { set snap [dict get $cont snap] }
                lassign [::auto_comment::asyncSpecFor $snap [dict get $cont prompt] \
                    [dict get $cont maxTokens] $turnTimeout [dict get $cont idle] \
                    $msgs [::auto_comment::continuationEffort $snap]] spec2 parser2
                if {[dict exists $spec2 error]} {
                    ::auto_comment::failTurn $token [dict get $spec2 error]
                    return
                }
                dict set st parser $parser2
                set ::auto_comment::async($token) $st
                set launchErr [::auto_comment::launchTurn $token $spec2]
                if {$launchErr ne ""} {
                    ::auto_comment::failTurn $token "ERROR: $launchErr"
                    return
                }
                return
            }
        }
        set finalText [::auto_comment::chainFinalText $newA $rawAccum]
        if {$finalText eq ""} { set finalText $errorText }
        if {$finalText eq ""} { set finalText "" }
        ::auto_comment::finishChain $token $finalText $allThink 1
        return
    }
    set finalText [::auto_comment::chainFinalText $newA $rawAccum]
    if {$finalText eq ""} {
        if {$errorText ne ""} {
            ::auto_comment::failTurn $token $errorText
            return
        }
        set finalText $text
    }
    ::auto_comment::finishChain $token $finalText $allThink 0
    return
}

# ::auto_comment::nativeChunk
#   A piece of the body sc_httpPost's worker has read. It is fed to the same
#   reader the curl pipe uses, so the live view is the same on both transports;
#   the finished body still arrives whole through ::auto_comment::nativeReply
#   and is what the reply is parsed from.
proc ::auto_comment::nativeChunk {token chunk} {
    if {![info exists ::auto_comment::async($token)]} { return }
    set st $::auto_comment::async($token)
    dict append st out $chunk
    set ::auto_comment::async($token) $st
    ::auto_comment::streamProgress $token
    return
}

# ::auto_comment::handBack
#   Hand a finished request's answer to its callback, after the progress command
#   has been told what to show: the finished reply, or "" when the request failed
#   - a half answer must not be left on screen as though it were the model's.
proc ::auto_comment::handBack {progress callback text {thinking ""}} {
    if {[string match "ERROR:*" $text]} {
        ::auto_comment::tellProgress $progress "" ""
    } else {
        ::auto_comment::tellProgress $progress $text $thinking
    }
    {*}$callback $text
    return
}

# ::auto_comment::parserResult parser body cut
#   Run a provider's reply parser (Gemini or DeepSeek) and return {text errorText}.
#   A reply that stopped at its output limit with thinking but no answer text is
#   reported by those parsers as "returned an empty response"; on a cut that is
#   not a failure to show yet - deliverTurn needs the empty answer plus the
#   message so it can hand the thinking back and ask for the answer only. Only
#   that specific empty-response message is deferred; parse errors and a stream
#   that ended early stay errors.
proc ::auto_comment::parserResult {parser body cut} {
    set parsed [{*}$parser $body]
    set errText ""
    if {$cut && [string match "ERROR:*" $parsed] \
            && [string match "*returned an empty response*" $parsed]} {
        set errText $parsed
        set parsed ""
    }
    return [list $parsed $errText]
}

# The worker answered: the status and the body, and nothing else. It is the same
# answer the curl pipe produced - the pipe's status code and its reply file - so
# the messages a user sees are the same on both transports.
proc ::auto_comment::nativeReply {token status body} {
    if {![info exists ::auto_comment::async($token)]} { return }
    set st $::auto_comment::async($token)
    set spec [dict get $st spec]
    set cb [dict get $st callback]
    set parser [dict get $st parser]
    set progress [dict get $st progress]
    ::auto_comment::chatCleanup $spec
    # The reply and error files belong to the curl path: this one is handed its
    # answer, and nothing will ever read them.
    catch { file delete -force [dict get $spec replyfile] }
    catch { file delete -force [dict get $spec errfile] }
    # Whether the request carried a key, which is what the 401 message is about:
    # the native path sends it from memory and writes no file, so asking about the
    # file said "no API key was sent" for a request that sent one.
    # Read from the request that went out, not from the settings: a key cleared
    # while the request was in flight did not un-send it.
    set auth 0
    catch {
        set auth [expr {[lsearch -glob -nocase [dict get $spec headers] "Authorization:*"] >= 0}]
    }
    # 0 is "nothing answered": the transport's own reason is in the body, and it
    # is the only thing worth reporting - the endpoint never spoke. WinHTTP
    # gives no reason for a failed send or receive, and an empty one must not
    # reach a provider parser, which reads "" as a reply it could not parse.
    set reason ""
    if {$status == 0} {
        set reason [string trim $body]
        set body ""
        if {$reason eq ""} { set reason "no response from the endpoint" }
    }
    if {$reason ne ""} {
        # Nothing answered, whatever the answer would have been parsed by: the
        # provider parsers report a parse failure on an empty string, and
        # "could not parse the reply (it may have been blocked by safety
        # filters)" is not what a timeout is.
        ::auto_comment::noteCut ""
        ::auto_comment::failTurn $token "ERROR: request failed: $reason"
        return
    }
    if {$parser ne ""} {
        # A status that is not a 2xx is not something to parse: the body is the
        # gateway's error page or its JSON, and handing that to a provider parser
        # reported "could not parse the DeepSeek response", which named the model
        # when the gateway was at fault. It also hid the class: a 5xx is what the
        # review's queue retries, and it cannot recognise a parse failure.
        if {[regexp {^[345][0-9][0-9]$} $status]} {
            ::auto_comment::failTurn $token \
                [::auto_comment::replyFailure $status $body $auth]
            return
        }
        # The parsers read a finish reason the way the chat path does: a reply that
        # stopped at its token limit is a stump, and the review asks once more
        # rather than writing half a sentence. The reason is reported through the
        # parser's own `cut` argument; a provider that gives none leaves it 0.
        # The payload is where the finish reason is, whatever will parse it: the
        # same reader the chat path uses answers for Gemini and DeepSeek too, so a
        # reply that stopped at its limit is a cut here as well, and the review asks
        # again instead of writing half a sentence.
        set cut 0
        catch { set cut [::auto_comment::noteCut $body] }
        set rawAnswer ""
        catch { set rawAnswer [::auto_comment::replyText $body] }
        lassign [::auto_comment::parserResult $parser $body $cut] parsed errText
        ::auto_comment::deliverTurn $token $parsed $rawAnswer $cut $body $errText
        return
    }
    set failure [::auto_comment::replyFailure $status $body $auth]
    if {$failure ne ""} {
        ::auto_comment::failTurn $token $failure
        return
    }
    if {$reason ne ""} {
        ::auto_comment::failTurn $token "ERROR: request failed: $reason"
        return
    }
    set streamErr [::auto_comment::streamError $body]
    if {$streamErr ne ""} { ::auto_comment::failTurn $token $streamErr ; return }
    set text [::auto_comment::finishReply $body]
    set rawAnswer ""
    catch { set rawAnswer [::auto_comment::replyText $body] }
    set cut 0
    catch { set cut [::auto_comment::noteCut $body] }
    set errText ""
    if {$text eq ""} {
        set errText "ERROR: [::auto_comment::emptyReplyError $status $body]"
    }
    ::auto_comment::deliverTurn $token $text $rawAnswer $cut $body $errText
    return
}

# The child's stdout (the status code, or the whole body for a native provider)
# is read as it arrives; EOF is the end of the request.
proc ::auto_comment::asyncRead {token} {
    if {![info exists ::auto_comment::async($token)]} { return }
    set st $::auto_comment::async($token)
    set chan [dict get $st chan]
    if {![eof $chan]} {
        set piece [read $chan]
        if {$piece ne ""} {
            dict append st out $piece
            set ::auto_comment::async($token) $st
            # The answer reaches the progress command as it arrives; the idle
            # timer is a silence gap, so every piece that arrives restarts it.
            ::auto_comment::armIdleTimer $token
            ::auto_comment::streamProgress $token
        }
        return
    }
    ::auto_comment::disarmIdleTimer $token
    dict append st out [read $chan]
    fileevent $chan readable {}
    catch { close $chan }
    set spec [dict get $st spec]
    set cb [dict get $st callback]
    set parser [dict get $st parser]
    set progress [dict get $st progress]
    # The status is read before the cleanup removes the dump file. A streamed
    # request has no reply file: its body is the pipe's own stdout, already
    # collected in `out`.
    set status ""
    if {[dict exists $spec headfile]} {
        set status [::auto_comment::statusFromHead \
            [::auto_comment::readAndDelete [dict get $spec headfile]]]
    }
    ::auto_comment::chatCleanup $spec
    set raw [expr {[dict exists $spec replyfile] ? [::auto_comment::readAndDelete [dict get $spec replyfile]] : [dict get $st out]}]
    set reason ""
    catch { set reason [string trim [::auto_comment::readAndDelete [dict get $spec errfile]]] }
    set idle ""
    catch { set idle [dict get $spec idle] }
    set reason [::auto_comment::curlTimeoutReason $reason $idle]
    if {[dict exists $spec replyfile]} {
        regexp {^([0-9]{3})} [string trim [dict get $st out]] -> status
    }
    set auth [expr {[dict get $spec authfile] ne ""}]

    if {$parser ne ""} {
        # The status and the transport's own failure come before the parser, as
        # they do on the native path: a refused key or a 5xx gateway must be
        # reported as that, not as the provider parser's "could not parse" or
        # "empty response", and a connection that never answered must keep its
        # transient failure text.
        if {$status eq "" || $status eq "000"} {
            ::auto_comment::noteCut ""
            if {$reason ne ""} {
                ::auto_comment::failTurn $token "ERROR: request failed: $reason"
                return
            }
            ::auto_comment::failTurn $token \
                "ERROR: [::auto_comment::emptyReplyError $status $raw]"
            return
        }
        if {[regexp {^[345][0-9][0-9]$} $status]} {
            ::auto_comment::noteCut ""
            ::auto_comment::failTurn $token \
                [::auto_comment::replyFailure $status $raw $auth]
            return
        }
        set cut 0
        catch { set cut [::auto_comment::noteCut $raw] }
        set rawAnswer ""
        catch { set rawAnswer [::auto_comment::replyText $raw] }
        lassign [::auto_comment::parserResult $parser $raw $cut] parsed errText
        ::auto_comment::deliverTurn $token $parsed $rawAnswer $cut $raw $errText
        return
    }
    set failure [::auto_comment::replyFailure $status $raw $auth]
    if {$failure ne ""} {
        ::auto_comment::failTurn $token $failure
        return
    }
    # A transfer that never completed reports 000 (or nothing) on stdout and
    # explains itself on stderr; without this it reads as an empty body from a
    # working endpoint, and the user is sent to check a URL that is fine. The
    # status test keeps a warning printed beside a good answer from being read as
    # a failed request.
    if {$reason ne "" && ($status eq "" || $status eq "000")} {
        ::auto_comment::failTurn $token "ERROR: request failed: $reason"
        return
    }
    set streamErr [::auto_comment::streamError $raw]
    if {$streamErr ne ""} { ::auto_comment::failTurn $token $streamErr ; return }
    set text [::auto_comment::finishReply $raw]
    set rawAnswer ""
    catch { set rawAnswer [::auto_comment::replyText $raw] }
    set cut 0
    catch { set cut [::auto_comment::noteCut $raw] }
    set errText ""
    if {$text eq ""} {
        set errText "ERROR: [::auto_comment::emptyReplyError $status $raw]"
    }
    ::auto_comment::deliverTurn $token $text $rawAnswer $cut $raw $errText
    return
}

# ::auto_comment::disarmIdleTimer token
#   Cancel the armed silence-gap timer for a request, if one is armed.
proc ::auto_comment::disarmIdleTimer {token} {
    if {![info exists ::auto_comment::async($token)]} { return }
    set st $::auto_comment::async($token)
    set old ""
    catch { set old [dict get $st idleTimer] }
    if {$old ne ""} { catch { after cancel $old } }
    dict set st idleTimer ""
    set ::auto_comment::async($token) $st
    return
}

# ::auto_comment::armIdleTimer token
#   Arm the reply-timeout timer for a curl-child request. The bound is a gap
#   between bytes (no bytes at all for the configured minutes), so every read
#   restarts it; it is not a throughput average. idle 0 disarms it. The native
#   sc_httpPost worker enforces the same gap itself and never arms this timer.
proc ::auto_comment::armIdleTimer {token} {
    if {![info exists ::auto_comment::async($token)]} { return }
    set st $::auto_comment::async($token)
    set old ""
    catch { set old [dict get $st idleTimer] }
    if {$old ne ""} { catch { after cancel $old } }
    set idle 0
    catch { set idle [dict get $st idle] }
    set id ""
    if {$idle > 0 && ![dict get $st native]} {
        set id [after [expr {$idle * 1000}] \
            [list ::auto_comment::idleExpired $token]]
    }
    dict set st idleTimer $id
    set ::auto_comment::async($token) $st
    return
}

# ::auto_comment::idleExpired token
#   No bytes arrived for the reply-timeout minutes: stop the curl child, clean up
#   its files and report the idle failure the prose queue retries. Cancelled here
#   rather than by curl's own slow-transfer option so a slow trickle that keeps
#   arriving is never mistaken for silence.
proc ::auto_comment::idleExpired {token} {
    if {![info exists ::auto_comment::async($token)]} { return }
    set st $::auto_comment::async($token)
    if {[dict get $st native]} { return }
    dict set st idleTimer ""
    set ::auto_comment::async($token) $st
    set idle 0
    catch { set idle [dict get $st idle] }
    set chan ""
    catch { set chan [dict get $st chan] }
    if {$chan ne ""} {
        set pid ""
        catch { set pid [pid $chan] }
        ::auto_comment::cancelChild $chan $pid
        fileevent $chan readable {}
        catch { close $chan }
    }
    set spec [dict get $st spec]
    ::auto_comment::chatCleanup $spec
    catch { file delete -force [dict get $spec replyfile] }
    catch { file delete -force [dict get $spec errfile] }
    catch { file delete -force [dict get $spec headfile] }
    ::auto_comment::failTurn $token \
        "ERROR: request failed: [::auto_comment::idleMessage $idle]"
    return
}

# ::auto_comment::cancelChild
#   Terminate the curl child of an in-flight request on any platform.
#
#   POSIX has kill(1); native Windows does not, and `catch {exec kill}` there
#   silently leaves the child running until a --max-time reaps it — and with
#   no request ceiling there is no --max-time at all — a cancelled request
#   that keeps going, whose reply could still land after the user cancelled.
#   taskkill /T takes the process tree instead.
#
#   Best-effort by nature: a child that has already exited is not an error,
#   and cancellation must never raise.
proc ::auto_comment::cancelChild {chan pid} {
    if {$pid eq ""} { return }
    if {[catch { exec kill $pid }]} {
        catch { exec taskkill.exe /PID $pid /T /F }
    }
    return
}

# ::auto_comment::cancelAsync
#   Stop a request that is still running: kill the child, drop the channel and
#   forget the token, so the callback never fires. A token that has already
#   answered is not an error.
proc ::auto_comment::cancelAsync {token} {
    if {$token eq "" || ![info exists ::auto_comment::async($token)]} { return }
    set st $::auto_comment::async($token)
    set wasNative 0
    catch { set wasNative [dict get $st native] }
    ::auto_comment::disarmIdleTimer $token
    set st $::auto_comment::async($token)
    set chan ""
    catch { set chan [dict get $st chan] }
    if {$chan ne ""} {
        set pid ""
        catch { set pid [pid $chan] }
        ::auto_comment::cancelChild $chan $pid
        fileevent $chan readable {}
        catch { close $chan }
    }
    if {$wasNative && [llength [info commands sc_httpPostCancel]] > 0} {
        # The worker marks this job cancelled and its transfer callback aborts
        # the in-flight request, so the serial worker is free for the next one.
        catch { sc_httpPostCancel [list ::auto_comment::nativeReply $token] }
    }
    set spec [dict get $st spec]
    ::auto_comment::chatCleanup $spec
    catch { file delete -force [dict get $spec replyfile] }
    catch { file delete -force [dict get $spec errfile] }
    catch { file delete -force [dict get $spec headfile] }
    unset ::auto_comment::async($token)
    return
}

# ::auto_comment::modelChoices
#   Returns the fallback list of model ids for the given provider.  These are
#   only defaults; the live list the settings dialog loads from the endpoint
#   replaces them when there is one.
#
proc ::auto_comment::modelChoices {provider} {
    switch -- $provider {
        ollama {
            # what the hosted service serves to a chat-completions client; "Load
            # Models" replaces this with the live list
            return {deepseek-v4.1-flash glm-5.3-flash kimi-k2.6 minimax-m3 gpt-oss:120b}
        }
        deepseek { return {deepseek-v4-pro deepseek-flash} }
        gemini {
            return {gemini-3.6-flash gemini-3.5-flash-lite gemini-2.5-flash gemini-2.5-flash-lite}
        }
        pgs {
            # A short seed from the model reference; the live list comes from
            # /api/tags when the section opens
            return {glm-5.3 deepseek-v4.1-flash-1214 deepseek-v4-flash kimi-k3 minimax-m3 qwen-3.8-27b hy4 mimo-v2.6-pro nemotron-3-ultra}
        }
        opencode {
            # Chat-completions models the gateway serves to other clients. GPT
            # and Grok are Responses, Claude and most Qwen are Messages, Jev is
            # SystemOne, and the free tier answers OpenCode itself (403 here):
            # listing any of those would only produce a failed request. "Load
            # Models" asks the gateway and filters the same way.
            return {glm-5.3-flash deepseek-v4.1-flash minimax-m3 kimi-k2.6 mistral-large-4}
        }
    }
    # local and openai list what the endpoint reports; nothing is guessed
    return {}
}

# ::auto_comment::syncModelCombo
#   Points a model combobox at the model variable of the currently selected
#   provider and refreshes its choices, so the user can pick the model every
#   time the Game Comment dialog is opened.
#
proc ::auto_comment::syncModelCombo {combo} {
    if {![winfo exists $combo]} { return }
    # "none" - and any value a hand-edited options file might hold - binds to a
    # scratch variable, so the model field stays empty instead of showing
    # Gemini's model beside "LLM Provider: none".
    switch -- $::auto_comment::provider {
        local    { set var ::auto_comment::localModel }
        ollama   { set var ::auto_comment::ollamaModel }
        openai   { set var ::auto_comment::openaiModel }
        opencode { set var ::auto_comment::opencodeModel }
        pgs      { set var ::auto_comment::pgsModel }
        gemini   { set var ::auto_comment::model }
        deepseek { set var ::auto_comment::deepseekModel }
        default  { set var ::auto_comment::noModel }
    }
    $combo configure -textvariable $var \
        -values [::auto_comment::modelChoices $::auto_comment::provider]
}

# ::auto_comment::syncProviderCombo
#   Show the stored provider in a provider combobox, and offer the labels. The
#   widget holds the label while ::auto_comment::provider holds the id, so a
#   caller that changes the provider (a test, a restored session) has one place
#   to bring the display back in step.
proc ::auto_comment::syncProviderCombo {combo} {
    if {![winfo exists $combo]} { return "" }
    $combo configure -values [::auto_comment::providerLabels]
    $combo set [::auto_comment::providerLabel $::auto_comment::provider]
    return [$combo get]
}

# ::auto_comment::pickProvider
#   Take the provider the user picked out of a label. Returns the stored id, or
#   "" when the label is not one of ours (nothing is changed then, so an
#   unreadable value cannot silently move the user to another channel).
proc ::auto_comment::pickProvider {label} {
    set id [::auto_comment::providerFromLabel $label]
    if {$id ne ""} { set ::auto_comment::provider $id }
    return $id
}

# ::auto_comment::chooseProvider
#   The settings dialog's <<ComboboxSelected>> handler: store the id the label
#   names, put the display back if the label was stale, and show that channel's
#   section.
proc ::auto_comment::chooseProvider {w} {
    ::auto_comment::pickProvider [$w.content.provider get]
    ::auto_comment::syncProviderCombo $w.content.provider
    ::auto_comment::syncProviderSections $w
    if {[winfo exists $w.content]} {
        ::auto_comment::settingsChanged $w
    }
}

# ::auto_comment::chooseProviderForModel
#   The Game Comment dialog's handler: the same label-to-id step, then the model
#   field follows the provider it now names.
proc ::auto_comment::chooseProviderForModel {combo modelCombo} {
    ::auto_comment::pickProvider [$combo get]
    ::auto_comment::syncProviderCombo $combo
    ::auto_comment::syncModelCombo $modelCombo
}

# ::auto_comment::refreshAfterSettings
#   Bring the calling dialog's provider and model comboboxes back in step after
#   the settings dialog closes: both may have been changed there.
proc ::auto_comment::refreshAfterSettings {modelCombo providerCombo} {
    ::auto_comment::syncProviderCombo $providerCombo
    ::auto_comment::syncModelCombo $modelCombo
}

# ::auto_comment::t
#   The translated text for an interface key, or the English fallback when a
#   language catalogue is not loaded (a Tcl harness sources this file alone).
#   New user-visible strings carry a key in tcl/lang/english.tcl so they can be
#   translated like the rest of the interface.
proc ::auto_comment::t {key fallback} {
    if {[llength [info commands ::tr]]} {
        set text [::tr $key]
        if {$text ne $key} { return $text }
    }
    return $fallback
}

# ::auto_comment::effortDefault
#   The value that means "send nothing": the model's own default.
proc ::auto_comment::effortDefault {} {
    return "model default"
}

# ::auto_comment::effortSpec
#   The reasoning-effort control for a provider: kind combo|entry|hidden, the
#   field label, the offered values (model default first), closed (1 when only
#   the offered values are valid), the hint beside it and an optional note.
#   Recomputed whenever the provider, endpoint or model changes. For the Ollama
#   channels it reads the /api/show answer from the cache; until that answer
#   lands the control is hidden (ollamaThinkingEnsure fetches it on the event
#   loop and effortAnswered rebuilds the field).
proc ::auto_comment::effortSpec {provider} {
    set def [::auto_comment::effortDefault]
    switch -- $provider {
        local -
        ollama {
            lassign [::auto_comment::ollamaChannelTarget $provider] base model
            set info [::auto_comment::ollamaThinkingLookup $base $model]
            if {$info eq ""} {
                if {$base eq "" || $model eq ""} {
                    # No endpoint or model to ask about: the free-text fallback
                    # below is what the field always showed without an answer.
                    set info [dict create status error values {} default ""]
                } else {
                    return [dict create kind hidden closed 0 label "" values {} hint "" note ""]
                }
            }
            switch -- [dict get $info status] {
                none {
                    return [dict create kind hidden closed 0 label "" values {} hint "" note ""]
                }
                ok {
                    set values [list $def]
                    foreach v [dict get $info values] { lappend values $v }
                    return [dict create kind combo closed 1 label [::auto_comment::t CoachEffortLabel "Reasoning effort:"] \
                        values $values \
                        hint [::auto_comment::t CoachEffortOllamaHint \
                            "Ollama's think setting for this model."] \
                        note ""]
                }
                default {
                    return [dict create kind combo closed 0 label [::auto_comment::t CoachEffortLabel "Reasoning effort:"] \
                        values [list $def true false] \
                        hint [::auto_comment::t CoachEffortOllamaUnreadHint \
                            "The model's thinking controls could not be read; true or false is sent as Ollama's think setting."] \
                        note ""]
                }
            }
        }
        openai -
        opencode {
            # A generic endpoint advertises nothing about its reasoning levels:
            # the field stays free text with a short list of common names, and
            # the hint says the names are not a guarantee. A first-party provider
            # whose model reference documents the values is its own channel (pgs).
            set values [concat [list $def] [::auto_comment::openaiCommonEfforts]]
            set hint [::auto_comment::t CoachEffortOpenAIUnknownHint \
                "This endpoint does not advertise its reasoning levels; these are common names, not a guaranteed list."]
            return [dict create kind combo closed 0 label [::auto_comment::t CoachEffortLabel "Reasoning effort:"] \
                values $values hint $hint note ""]
        }
        pgs {
            set values [concat [list $def] [::auto_comment::pgsEffortChoices]]
            set hint [::auto_comment::t CoachEffortPGSHint \
                "Sent as reasoning_effort. model default sends nothing; none turns thinking off where the model supports it, and higher levels ask for more thinking."]
            set note [::auto_comment::pgsEffortNote [::auto_comment::providerModel]]
            if {$note ne ""} { append hint " " $note }
            return [dict create kind combo closed 0 label [::auto_comment::t CoachEffortLabel "Reasoning effort:"] \
                values $values hint $hint note ""]
        }
        gemini {
            switch -- [::auto_comment::geminiEffortMode $::auto_comment::model] {
                level {
                    return [dict create kind combo closed 1 \
                        label [::auto_comment::t CoachThinkingLevelLabel "Thinking level:"] \
                        values [concat [list $def] [::auto_comment::geminiEffortLevels $::auto_comment::model]] \
                        hint [::auto_comment::t CoachEffortGeminiLevelHint \
                            "How much the model may think before it answers."] \
                        note ""]
                }
                budget {
                    return [dict create kind entry closed 0 \
                        label [::auto_comment::t CoachThinkingBudgetLabel "Thinking budget:"] \
                        values {} \
                        hint [::auto_comment::t CoachEffortGeminiBudgetHint \
                            "Tokens the model may spend thinking, or 0 to turn thinking off where the model allows it."] \
                        note ""]
                }
                default {
                    return [dict create kind hidden closed 0 label "" values {} hint "" note ""]
                }
            }
        }
        deepseek {
            return [dict create kind combo closed 1 label [::auto_comment::t CoachEffortLabel "Reasoning effort:"] \
                values [list $def none low high max] \
                hint [::auto_comment::t CoachEffortDeepSeekHint \
                    "DeepSeek's reasoning effort for this request."] \
                note ""]
        }
    }
    return [dict create kind hidden closed 0 label "" values {} hint "" note ""]
}

# ::auto_comment::ollamaThinkingBase
#   The native API root /api/show sits under for an Ollama channel.
proc ::auto_comment::ollamaThinkingBase {provider} {
    if {$provider eq "ollama"} { return $::auto_comment::ollamaBase }
    return "[::auto_comment::baseUrl $::auto_comment::localUrl]/api"
}

# ::auto_comment::ollamaThinkingKey
#   The key /api/show carries for an Ollama channel: the hosted service needs
#   one, a local server is never sent a cloud key.
proc ::auto_comment::ollamaThinkingKey {provider} {
    if {$provider eq "ollama"} { return $::auto_comment::ollamaKey }
    return ""
}

# ::auto_comment::ollamaChannelTarget
#   The /api/show base and model for an Ollama channel's current settings; an
#   unset endpoint or model comes back as "".
proc ::auto_comment::ollamaChannelTarget {provider} {
    return [list [::auto_comment::ollamaThinkingBase $provider] \
        [::auto_comment::providerModel]]
}

# ::auto_comment::parseOllamaThinking
#   Read /api/show's thinking block. Returns {answered values default}:
#   answered is 0 when the body carries no thinking key (a model without one),
#   and values is the list of strings the server reported (booleans arrive as
#   "false"/"true", named levels as their own names).
proc ::auto_comment::parseOllamaThinking {raw} {
    set at [string first "\"thinking\"" $raw]
    if {$at < 0} { return [list 0 {} ""] }
    if {![regexp -indices -start $at {"thinking"\s*:\s*\{} $raw m]} {
        return [list 0 {} ""]
    }
    set open [lindex $m 1]
    set obj [::auto_comment::jsonValueAt $raw $open]
    if {$obj eq ""} { return [list 0 {} ""] }
    set values {}
    if {[regexp {"values"\s*:\s*\[(.*?)\]} $obj -> inner]} {
        foreach item [split $inner ","] {
            set item [string trim $item]
            if {$item eq ""} { continue }
            if {[string index $item 0] eq "\"" && [string index $item end] eq "\""} {
                set item [string range $item 1 end-1]
            }
            lappend values $item
        }
    }
    set default ""
    if {[regexp {"default"\s*:\s*("(?:[^"\\]|\\.)*"|true|false|[0-9.]+)} $obj -> d]} {
        if {[string index $d 0] eq "\""} {
            set default [string range $d 1 end-1]
        } else {
            set default $d
        }
    }
    return [list 1 $values $default]
}

# ::auto_comment::ollamaShowCmd
#   The curl request that asks <base>/show about one model, with the config file
#   carrying its key (or ""). Used by the event-loop fetcher ollamaThinkingAsync.
proc ::auto_comment::ollamaShowCmd {base model key} {
    set url "[string trimright $base /]/show"
    set body "{\"model\":\"[::auto_comment::escapeJson $model]\"}"
    set cmd [list curl -s -L --fail --max-time 8 --connect-timeout 4 \
        -H {Content-Type: application/json}]
    if {[regexp -nocase {^https://} $url]} { lappend cmd --proto-redir =https }
    set authfile ""
    if {$key ne "" && [::auto_comment::cleartextKeyError $url $key] eq ""} {
        if {![catch {set authfile [::auto_comment::writeCurlConfig \
                "Authorization: Bearer $key"]} err]} {
            lappend cmd --config $authfile
        }
    }
    lappend cmd -X POST -d $body $url
    return [dict create cmd $cmd authfile $authfile]
}

# ::auto_comment::ollamaThinkingResult
#   Turn /api/show's exit state and output into the answer dict: status ok with
#   the thinking values the server reported, status none when the endpoint
#   answered and the model carries no thinking control, or status error when
#   the request failed.
proc ::auto_comment::ollamaThinkingResult {ok raw} {
    if {!$ok} { return [dict create status error values {} default ""] }
    lassign [::auto_comment::parseOllamaThinking $raw] answered values default
    if {$answered && [llength $values] > 0 && $values ne "false"} {
        return [dict create status ok values $values default $default]
    }
    return [dict create status none values {} default ""]
}

# ::auto_comment::ollamaThinkingLookup
#   The cached /api/show answer for base and model, or "" when it has not been
#   read yet (the request may still be in flight). Never blocks: the dialog uses
#   ollamaThinkingEnsure and shows no control until the answer lands.
proc ::auto_comment::ollamaThinkingLookup {base model} {
    variable thinkingCache
    if {![info exists thinkingCache]} { set thinkingCache [dict create] }
    set ck [list $base $model]
    if {[dict exists $thinkingCache $ck]} { return [dict get $thinkingCache $ck] }
    return ""
}

# ::auto_comment::ollamaThinkingAsync
#   Ask an Ollama-style server what thinking controls a model supports:
#   POST <base>/show {"model": ...} answers with thinking: {values, default},
#   returned in a dict status ok|none|error, values, default. The curl child's
#   stdout is read by fileevent (curlAsync), so the Tk thread stays live while
#   a slow or dead endpoint is asked. The answer is cached per base and model
#   and handed to every callback waiting on it; a second caller while the
#   request is in flight shares it instead of sending another request.
proc ::auto_comment::ollamaThinkingAsync {base model key callback} {
    variable thinkingCache
    variable thinkingInflight
    if {![info exists thinkingCache]} { set thinkingCache [dict create] }
    if {![info exists thinkingInflight]} { set thinkingInflight [dict create] }
    set ck [list $base $model]
    if {[dict exists $thinkingCache $ck]} {
        {*}$callback [dict get $thinkingCache $ck]
        return
    }
    if {$base eq "" || $model eq ""} {
        set result [dict create status error values {} default ""]
        dict set thinkingCache $ck $result
        {*}$callback $result
        return
    }
    if {[dict exists $thinkingInflight $ck]} {
        dict lappend thinkingInflight $ck $callback
        return
    }
    dict set thinkingInflight $ck [list $callback]
    set req [::auto_comment::ollamaShowCmd $base $model $key]
    ::auto_comment::curlAsync [dict get $req cmd] [list \
        ::auto_comment::ollamaThinkingDone $ck [dict get $req authfile]]
    return
}

# ::auto_comment::ollamaThinkingDone
#   The /api/show request finished: drop its key file, cache the answer under
#   the base and model it was asked for, and hand it to every waiting callback.
proc ::auto_comment::ollamaThinkingDone {ck authfile ok raw} {
    variable thinkingCache
    variable thinkingInflight
    if {$authfile ne ""} { catch { file delete -force $authfile } }
    set result [::auto_comment::ollamaThinkingResult $ok $raw]
    dict set thinkingCache $ck $result
    set waiting {}
    if {[info exists thinkingInflight] && [dict exists $thinkingInflight $ck]} {
        set waiting [dict get $thinkingInflight $ck]
        dict unset thinkingInflight $ck
    }
    foreach callback $waiting { {*}$callback $result }
    return
}

# ::auto_comment::ollamaThinkingEnsure
#   Start the /api/show request behind a dialog's effort control when its answer
#   is not cached yet and the endpoint and model are both set. The field is
#   rebuilt when the answer arrives (effortAnswered).
proc ::auto_comment::ollamaThinkingEnsure {w provider} {
    lassign [::auto_comment::ollamaChannelTarget $provider] base model
    if {$base eq "" || $model eq ""} { return }
    if {[::auto_comment::ollamaThinkingLookup $base $model] ne ""} { return }
    ::auto_comment::ollamaThinkingAsync $base $model \
        [::auto_comment::ollamaThinkingKey $provider] \
        [list ::auto_comment::effortAnswered $w $provider]
    return
}

# ::auto_comment::effortAnswered
#   A /api/show answer for the active Ollama channel has landed: rebuild the
#   effort control when the channel that asked is still the active provider,
#   and let the window grow to fit it. The closed-choice check in
#   buildEffortField then keeps the saved effort when the model offers it and
#   resets it to the model default when it does not. An answer for a closed
#   dialog or another active provider rebuilds nothing; the cache keeps it for
#   the next time that channel is shown, and ollamaThinkJson already keeps an
#   unoffered value out of a request built meanwhile. The saved effort is never
#   reset for the pending window itself, so it survives whatever order the user
#   visits the channels in; the window is guarded at the request instead
#   (effortLookupPending).
#   The answer itself is already in thinkingCache, so result is not needed here.
proc ::auto_comment::effortAnswered {w provider result} {
    if {![winfo exists $w] || ![winfo exists $w.content.$provider]} { return }
    if {$::auto_comment::provider ne $provider} { return }
    ::auto_comment::buildEffortField $w $provider
    ::auto_comment::refitDialog $w
    return
}

# ::auto_comment::openaiCommonEfforts
#   Common effort names offered as a datalist when the endpoint and model pair is
#   not in the capability table. They are suggestions, not a guarantee: the field
#   stays free text.
proc ::auto_comment::openaiCommonEfforts {} {
    return {low medium high}
}

# ::auto_comment::pgsEffortChoices
#   The reasoning_effort values offered for Phoenix Grove models: the scale its
#   model reference documents (none turns thinking off on the models that think
#   by default; none, high and max are its own examples), measured on glm-5.3
#   (low and medium on a coach prompt; minimal, high, xhigh and max accepted).
proc ::auto_comment::pgsEffortChoices {} {
    return {none minimal low medium high xhigh max}
}

# ::auto_comment::pgsEffortNote
#   The model-specific sentence Phoenix Grove's model reference supports: which
#   models think by default, which do not, and what to choose for each case.
#   "" when the reference gives no per-model note.
proc ::auto_comment::pgsEffortNote {model} {
    set m [string tolower [string trim $model]]
    if {$m in {deepseek-v4-flash deepseek-v4-flash-0731 deepseek-v4.1-flash-1017}} {
        return [::auto_comment::t CoachEffortPGSThinkOff \
            "Documented for this model: it does not think by default; choose high or max to turn thinking on."]
    }
    if {$m in {deepseek-v4.1-flash-1214 hy4 hy4-flash}} {
        return [::auto_comment::t CoachEffortPGSThinkOn \
            "Documented for this model: it thinks by default; choose none for a fast, direct answer."]
    }
    return ""
}

# ::auto_comment::buildEffortField
#   Fill the effort area of the active provider's section from effortSpec. The
#   frame exists from dialog construction so hiding the control leaves the rest
#   of the section where it is. A closed choice set resets a value it no longer
#   offers to the model default, so switching to that provider cannot leave
#   another provider's effort name in the field once its choices are known.
#   For the Ollama channels the /api/show request starts here when its answer
#   is not cached; the field stays hidden until the answer lands
#   (effortAnswered rebuilds it) and the saved effort is left as it is
#   meanwhile: a request built in that window sends none (effortLookupPending)
#   and one built after a cached answer drops a value the model does not offer
#   (ollamaThinkJson).
proc ::auto_comment::buildEffortField {w provider} {
    set box $w.content.$provider.effortbox
    if {![winfo exists $box]} { return }
    foreach child [winfo children $box] { catch { destroy $child } }
    set spec [::auto_comment::effortSpec $provider]
    if {$provider eq "local" || $provider eq "ollama"} {
        ::auto_comment::ollamaThinkingEnsure $w $provider
    }
    set kind [dict get $spec kind]
    if {$kind eq "hidden"} { return }
    variable reasoningEffort
    set values [dict get $spec values]
    if {[dict get $spec closed] && $reasoningEffort ni $values} {
        set reasoningEffort [::auto_comment::effortDefault]
    }
    ttk::label $box.lbl -text [dict get $spec label]
    pack $box.lbl -anchor w
    if {$kind eq "entry"} {
        ttk::entry $box.control -width 12 -textvariable ::auto_comment::reasoningEffort
    } else {
        ttk::combobox $box.control -width 30 -textvariable ::auto_comment::reasoningEffort \
            -values $values
    }
    pack $box.control -anchor w -pady {0 3}
    bind $box.control <<ComboboxSelected>> [list ::auto_comment::presetSelectionClear $w]
    bind $box.control <KeyRelease> [list ::auto_comment::presetSelectionClear $w]
    set hint [dict get $spec hint]
    if {$hint ne ""} {
        ttk::label $box.hint -text $hint -justify left -wraplength 420
        pack $box.hint -anchor w
    }
    return
}

# ::auto_comment::settingsChanged
#   The provider, endpoint or model changed: recompute the effort control and
#   refresh the model list for the newly active provider.
proc ::auto_comment::settingsChanged {w} {
    if {![winfo exists $w.content]} { return }
    ::auto_comment::presetSelectionClear $w
    ::auto_comment::buildEffortField $w $::auto_comment::provider
    ::auto_comment::autoLoadModels $w $::auto_comment::provider
    return
}

# ::auto_comment::modelChanged
#   The model field changed: the effort control depends on the model family, so
#   it is rebuilt without refetching the model list.
proc ::auto_comment::modelChanged {w} {
    if {![winfo exists $w.content]} { return }
    ::auto_comment::presetSelectionClear $w
    ::auto_comment::buildEffortField $w $::auto_comment::provider
    return
}

# ::auto_comment::presetSelectionClear
#   A field changed by hand: the dropdown stops showing a preset name as though
#   that preset were still the live set. The edit target is kept, so pressing
#   Update after changing a loaded preset still updates that preset.
proc ::auto_comment::presetSelectionClear {w} {
    if {![info exists ::auto_comment::selectedPreset] || $::auto_comment::selectedPreset eq ""} { return }
    set ::auto_comment::selectedPreset ""
    catch { $w.content.presets.combo set "" }
    return
}

# ::auto_comment::loadLimitFields
#   Show the stored total time limit and reply timeout in the Coach tab's fields.
proc ::auto_comment::loadLimitFields {w} {
    if {![winfo exists $w.content.limits]} { return }
    set ::auto_comment::ceilingNoLimit \
        [expr {[::auto_comment::requestCeilingValue] == 0 ? 1 : 0}]
    ::auto_comment::toggleCeiling $w
    return
}

# ::auto_comment::toggleCeiling
#   The No limit tick owns the seconds entry: checked disables it and means 0.
proc ::auto_comment::toggleCeiling {w} {
    if {![winfo exists $w.content.limits.ceiling]} { return }
    if {$::auto_comment::ceilingNoLimit} {
        catch { $w.content.limits.ceiling configure -state disabled }
        set ::auto_comment::requestCeiling 0
    } else {
        catch { $w.content.limits.ceiling configure -state normal }
        if {[string trim $::auto_comment::requestCeiling] eq "0"} {
            set ::auto_comment::requestCeiling ""
        }
    }
    return
}

# ::auto_comment::toggleCeilingAndClear
#   The No limit tick was clicked by the user: toggle as usual and drop any
#   preset shown in the dropdown.
proc ::auto_comment::toggleCeilingAndClear {w} {
    ::auto_comment::toggleCeiling $w
    ::auto_comment::presetSelectionClear $w
    return
}

# ::auto_comment::presetDict
#   The saved coach presets as a dict of name -> settings, empty when none exist.
proc ::auto_comment::presetDict {} {
    if {![info exists ::reviewopt(coach_presets)]} { return [dict create] }
    set raw $::reviewopt(coach_presets)
    if {[catch {dict size $raw}]} { return [dict create] }
    return $raw
}

# ::auto_comment::presetNames
#   The saved preset names, sorted.
proc ::auto_comment::presetNames {} {
    return [lsort [dict keys [::auto_comment::presetDict]]]
}

# ::auto_comment::presetSettings
#   The coach settings a preset captures: the active provider, its endpoint and
#   model, the reasoning effort, the total time limit and the reply timeout, plus
#   the NAME of the key field the provider uses - never the key's value.
proc ::auto_comment::presetSettings {} {
    set p $::auto_comment::provider
    set endpoint ""
    set model ""
    set keyField ""
    switch -- $p {
        local {
            set endpoint $::auto_comment::localUrl
            set model $::auto_comment::localModel
        }
        ollama {
            set model $::auto_comment::ollamaModel
            set keyField ollamaKey
        }
        openai {
            set endpoint $::auto_comment::openaiUrl
            set model $::auto_comment::openaiModel
            set keyField openaiKey
        }
        opencode {
            set model $::auto_comment::opencodeModel
            set keyField opencodeKey
        }
        pgs {
            set model $::auto_comment::pgsModel
            set keyField pgsKey
        }
        gemini {
            set model $::auto_comment::model
            set keyField apiKey
        }
        deepseek {
            set model $::auto_comment::deepseekModel
            set keyField deepseekApiKey
        }
    }
    return [dict create provider $p endpoint $endpoint model $model \
        effort $::auto_comment::reasoningEffort \
        ceiling [::auto_comment::requestCeilingValue] \
        idle [::auto_comment::idleTimeoutValue] keyField $keyField]
}

# ::auto_comment::presetSave
#   Save the live settings under a name. Returns the trimmed name, or "" when
#   it is empty.
proc ::auto_comment::presetSave {name} {
    set name [string trim $name]
    if {$name eq ""} { return "" }
    set d [::auto_comment::presetDict]
    dict set d $name [::auto_comment::presetSettings]
    set ::reviewopt(coach_presets) $d
    return $name
}

# ::auto_comment::presetUpdate
#   Overwrite an existing preset with the live settings. A name that is not
#   saved is refused rather than silently created by Update.
proc ::auto_comment::presetUpdate {name} {
    if {![dict exists [::auto_comment::presetDict] $name]} { return 0 }
    ::auto_comment::presetSave $name
    return 1
}

# ::auto_comment::presetDelete
#   Remove a saved preset.
proc ::auto_comment::presetDelete {name} {
    set d [::auto_comment::presetDict]
    if {![dict exists $d $name]} { return 0 }
    dict unset d $name
    set ::reviewopt(coach_presets) $d
    return 1
}

# ::auto_comment::presetApply
#   Fill the live coach settings from a saved preset. Keys are never touched:
#   the preset only names the key field its provider uses.
proc ::auto_comment::presetApply {name} {
    set d [::auto_comment::presetDict]
    if {![dict exists $d $name]} { return 0 }
    set s [dict get $d $name]
    set p [dict get $s provider]
    if {$p ni [::auto_comment::providerList]} { return 0 }
    set ::auto_comment::provider $p
    set endpoint ""
    catch { set endpoint [dict get $s endpoint] }
    switch -- $p {
        local {
            if {$endpoint ne ""} { set ::auto_comment::localUrl $endpoint }
            set ::auto_comment::localModel [dict get $s model]
        }
        ollama { set ::auto_comment::ollamaModel [dict get $s model] }
        openai {
            if {$endpoint ne ""} { set ::auto_comment::openaiUrl $endpoint }
            set ::auto_comment::openaiModel [dict get $s model]
        }
        opencode { set ::auto_comment::opencodeModel [dict get $s model] }
        pgs { set ::auto_comment::pgsModel [dict get $s model] }
        gemini { set ::auto_comment::model [dict get $s model] }
        deepseek { set ::auto_comment::deepseekModel [dict get $s model] }
    }
    catch { set ::auto_comment::reasoningEffort [dict get $s effort] }
    catch { set ::auto_comment::requestCeiling [dict get $s ceiling] }
    catch { set ::auto_comment::idleTimeout [dict get $s idle] }
    return 1
}

# ::auto_comment::refreshPresetCombo
#   Point the dialog's preset dropdown at the saved names.
proc ::auto_comment::refreshPresetCombo {w} {
    if {![winfo exists $w.content.presets.combo]} { return }
    catch { $w.content.presets.combo configure -values [::auto_comment::presetNames] }
    set current ""
    catch { set current $::auto_comment::selectedPreset }
    if {$current ni [::auto_comment::presetNames]} {
        set ::auto_comment::selectedPreset ""
        catch { $w.content.presets.combo set "" }
    }
    return
}

# ::auto_comment::presetChosen
#   The preset dropdown changed: apply the named preset to the live fields and
#   bring the dialog's controls in step. No preset is marked active.
proc ::auto_comment::presetChosen {w} {
    set name ""
    catch { set name [$w.content.presets.combo get] }
    if {$name eq "" || ![::auto_comment::presetApply $name]} { return }
    ::auto_comment::syncProviderCombo $w.content.provider
    ::auto_comment::syncProviderSections $w
    ::auto_comment::loadLimitFields $w
    ::auto_comment::settingsChanged $w
    # settingsChanged clears the selection as a hand edit would; the preset is
    # the live set right now, so name it in the dropdown (no other marker).
    set ::auto_comment::selectedPreset $name
    set ::auto_comment::presetEditTarget $name
    catch { $w.content.presets.combo set $name }
    return
}

# ::auto_comment::presetAskName
#   A small modal prompt for a preset name. Returns the trimmed name, or "" when
#   the user cancelled.
proc ::auto_comment::presetAskName {w title initial} {
    set top "$w.presetName"
    catch { destroy $top }
    toplevel $top
    wm title $top $title
    wm transient $top [winfo toplevel $w]
    ttk::label $top.lbl -text [::auto_comment::t CoachPresetName "Preset name:"]
    pack $top.lbl -anchor w -padx 10 -pady {8 2}
    set ::auto_comment::presetNameEntry $initial
    ttk::entry $top.entry -width 30 -textvariable ::auto_comment::presetNameEntry
    pack $top.entry -anchor w -padx 10 -pady {0 8}
    ttk::frame $top.buttons
    pack $top.buttons -fill x -padx 10 -pady {0 8}
    ttk::button $top.buttons.ok -text [::auto_comment::t OK "OK"] \
        -command [list apply {{top} { set ::auto_comment::presetNameResult $::auto_comment::presetNameEntry ; destroy $top }} $top]
    pack $top.buttons.ok -side right -padx 3
    ttk::button $top.buttons.cancel -text [::auto_comment::t Cancel "Cancel"] \
        -command [list apply {{top} { set ::auto_comment::presetNameResult "" ; destroy $top }} $top]
    pack $top.buttons.cancel -side right
    bind $top.entry <Return> [list $top.buttons.ok invoke]
    bind $top <Escape> [list $top.buttons.cancel invoke]
    set ::auto_comment::presetNameResult ""
    catch { grab $top }
    catch { focus -force $top.entry }
    tkwait window $top
    return [string trim $::auto_comment::presetNameResult]
}

# ::auto_comment::presetSaveAs
#   The Save as... button: ask for a name, save the live settings under it and
#   select it in the dropdown.
proc ::auto_comment::presetSaveAs {w} {
    set name [::auto_comment::presetAskName $w \
        [::auto_comment::t CoachPresetSaveTitle "Save preset"] ""]
    if {$name eq ""} { return }
    ::auto_comment::presetSave $name
    set ::auto_comment::selectedPreset $name
    set ::auto_comment::presetEditTarget $name
    ::auto_comment::refreshPresetCombo $w
    catch { $w.content.presets.combo set $name }
    return
}

# ::auto_comment::presetUpdateButton
#   The Update button: overwrite the selected preset with the live settings. If
#   the dropdown was cleared by editing a field, the last chosen preset is still
#   the update target.
proc ::auto_comment::presetUpdateButton {w} {
    set name ""
    catch { set name [$w.content.presets.combo get] }
    if {$name eq ""} {
        catch { set name $::auto_comment::presetEditTarget }
    }
    if {$name eq ""} { return }
    if {[::auto_comment::presetUpdate $name]} {
        set ::auto_comment::selectedPreset $name
        set ::auto_comment::presetEditTarget $name
        ::auto_comment::refreshPresetCombo $w
        catch { $w.content.presets.combo set $name }
    }
    return
}

# ::auto_comment::presetDeleteButton
#   The Delete button: remove the selected preset and clear the selection.
proc ::auto_comment::presetDeleteButton {w} {
    set name ""
    catch { set name [$w.content.presets.combo get] }
    if {$name eq ""} {
        catch { set name $::auto_comment::presetEditTarget }
    }
    if {$name eq ""} { return }
    if {[::auto_comment::presetDelete $name]} {
        set ::auto_comment::selectedPreset ""
        set ::auto_comment::presetEditTarget ""
        catch { $w.content.presets.combo set "" }
        ::auto_comment::refreshPresetCombo $w
    }
    return
}

# ::auto_comment::openSettings
#   Opens Review Settings on an open engine window - the coach fields are its
#   Coach tab now - and, once the window is closed, refreshes the supplied
#   comboboxes in case the provider or model was changed there. Kept as a
#   wrapper so a caller that opened the old coach dialog by itself still
#   reaches the settings.
#
proc ::auto_comment::openSettings {combo {providerCombo ""}} {
    if {[llength [info commands ::enginewin::reviewSettings]] == 0} { return "" }
    if {![array exists ::enginewin::engState]} { return "" }
    set id ""
    foreach cand [lsort [array names ::enginewin::engState]] {
        if {[winfo exists [::enginewin::reviewWindow $cand]]} {
            set id $cand
            break
        }
    }
    if {$id eq ""} { return "" }
    set w [::enginewin::reviewSettings $id]
    if {[winfo exists $w]} {
        # The script runs when the window is destroyed, so `winfo exists` has to
        # be evaluated then: in a double-quoted bind it would be substituted
        # here, the test would become a constant, and the refresh never ran.
        set script "if {!\[winfo exists $w\]} { ::auto_comment::refreshAfterSettings \[list $combo\] \[list $providerCombo\] }"
        bind $w <Destroy> "+$script"
    }
    return $w
}

# ::auto_comment::refitDialog
#   Resize the Review Settings window that holds `w` (the Coach tab) when a
#   section grows after a provider switch: the remembered size is the reader's
#   own, so the window is only grown when the content needs more room, never
#   shrunk back, and a window that would hang past the bottom edge is lifted by
#   the overlap. The position is read back from wm geometry, the same outer
#   coordinates wm geometry sets, so re-applying it never assumes how the window
#   manager counts decorations and repeated calls leave the dialog where it is.
proc ::auto_comment::refitDialog {w} {
    set top [winfo toplevel $w]
    if {![winfo exists $top] || ![winfo ismapped $top]} { return }
    update idletasks
    set wd [winfo reqwidth $top]
    set ht [winfo reqheight $top]
    set maxW [expr {[winfo screenwidth $top] - 40}]
    set maxH [expr {[winfo screenheight $top] - 80}]
    if {$maxW < 200} { set maxW 200 }
    if {$maxH < 100} { set maxH 100 }
    if {$wd > $maxW} { set wd $maxW }
    if {$ht > $maxH} { set ht $maxH }
    set curW [winfo width $top]
    set curH [winfo height $top]
    if {$wd < $curW} { set wd $curW }
    if {$ht < $curH} { set ht $curH }
    # Capping the height is not enough on its own: the window keeps its top, so
    # a capped dialog can still hang past the bottom edge. Lift it by the
    # overlap it would have, leaving a dialog that fits where the user put it.
    set x [winfo x $top]
    set y [winfo y $top]
    if {[regexp {^[0-9]+x[0-9]+([+-][0-9]+)([+-][0-9]+)$} [wm geometry $top] -> gx gy]} {
        scan $gx %d x
        scan $gy %d y
    }
    set limit [expr {[winfo screenheight $top] - 40}]
    set over [expr {$y + $ht - $limit}]
    if {$over > 0} {
        set y [expr {max(0, $y - $over)}]
        wm geometry $top "${wd}x${ht}+${x}+${y}"
    } elseif {$wd != $curW || $ht != $curH} {
        wm geometry $top "${wd}x${ht}"
    }
    return
}

# ::auto_comment::syncProviderSections
#   Show only the section that belongs to the selected provider. Five sets of
#   fields packed at once is unreadable, and the dialog is the only place a user
#   finds out that a local model needs no key.
proc ::auto_comment::syncProviderSections {w} {
    if {![winfo exists $w.content]} { return }
    set want $::auto_comment::provider
    if {$want ni {none local ollama openai opencode pgs gemini deepseek}} { set want none }
    # The "no model yet" note lives in a frame called "note", not "none"; without
    # this the default provider matched no section and the dialog opened with no
    # body at all - which is the one state a fresh install is in.
    set show [expr {$want eq "none" ? "note" : $want}]
    foreach name {note local ollama openai opencode pgs gemini deepseek} {
        set frame $w.content.$name
        if {![winfo exists $frame]} { continue }
        if {$name eq $show} {
            # Plain pack, no -before: every section is a child of $w.content, which
            # is itself packed above $w.buttons, so the order inside the content
            # frame is all that matters - and Tk refuses -before across masters.
            pack $frame -fill x -pady {0 10}
        } else {
            pack forget $frame
        }
    }
    # The sections are very different heights, so a switch from "none" to a
    # five-widget section would otherwise leave the dialog sized for two lines.
    ::auto_comment::refitDialog $w
}

# ::auto_comment::settingsVars
#   The saved options the Coach tab edits, fully qualified. Cancel puts them
#   back from the snapshot taken when Review Settings opened: the tab edits the
#   live variables, and leaving an edit behind would let the next options write
#   keep a cancelled edit.
proc ::auto_comment::settingsVars {} {
    return [list \
        ::auto_comment::provider \
        ::auto_comment::localUrl ::auto_comment::localModel \
        ::auto_comment::openaiUrl ::auto_comment::openaiKey ::auto_comment::openaiModel \
        ::auto_comment::ollamaKey ::auto_comment::ollamaModel \
        ::auto_comment::opencodeKey ::auto_comment::opencodeModel \
        ::auto_comment::pgsKey ::auto_comment::pgsModel \
        ::auto_comment::apiKey ::auto_comment::model \
        ::auto_comment::deepseekApiKey ::auto_comment::deepseekModel \
        ::auto_comment::requestCeiling ::auto_comment::idleTimeout \
        ::auto_comment::reasoningEffort \
        {::reviewopt(coach_presets)}]
}

# ::auto_comment::settingsSnapshot
#   The coach values as they are now, in a dict keyed by variable name.
proc ::auto_comment::settingsSnapshot {} {
    set snap [dict create]
    foreach var [::auto_comment::settingsVars] {
        if {[info exists $var]} {
            dict set snap $var [set $var]
        } else {
            dict set snap $var ""
        }
    }
    return $snap
}

# ::auto_comment::settingsRestore snap
#   Put back the values settingsSnapshot recorded.
proc ::auto_comment::settingsRestore {snap} {
    if {[llength $snap] == 0} { return }
    dict for {var value} $snap {
        set $var $value
    }
    return
}

# ::auto_comment::settingsError
#   The reason the coach fields cannot be saved, or "" when they can. The two
#   bounded fields are normalised on success: the total time limit is stored as
#   seconds (0 for No limit) and the reply timeout as whole minutes. The effort
#   control needs no check here: buildEffortField has already reset a value a
#   closed choice set does not offer to the model default.
proc ::auto_comment::settingsError {} {
    if {[info exists ::auto_comment::ceilingNoLimit] && $::auto_comment::ceilingNoLimit} {
        set ::auto_comment::requestCeiling 0
    } else {
        set err [::auto_comment::ceilingError $::auto_comment::requestCeiling]
        if {$err ne ""} { return $err }
        set ::auto_comment::requestCeiling [string trim $::auto_comment::requestCeiling]
    }
    set err [::auto_comment::idleError $::auto_comment::idleTimeout]
    if {$err ne ""} { return $err }
    set ::auto_comment::idleTimeout [string trim $::auto_comment::idleTimeout]
    return ""
}

# ::auto_comment::buildSettings root
#   Build the Coach settings into `root`, the Coach tab of Review Settings: the
#   preset row, the provider selector, the two time limits and the provider
#   sections. The controls live at $root.content.*, the path every
#   ::auto_comment handler is passed. The window's own OK/Cancel row and the
#   option write belong to ::enginewin::reviewSettings.
proc ::auto_comment::buildSettings {root} {
    set w $root
    # One model-list fetch per endpoint for this window session: closing and
    # reopening Review Settings starts a fresh session with a fresh cache. The
    # session number lets an answer from a closed window be told apart and
    # dropped.
    set ::auto_comment::modelCache [dict create]
    set ::auto_comment::modelInflight [dict create]
    if {![info exists ::auto_comment::modelSession]} {
        set ::auto_comment::modelSession 0
    }
    incr ::auto_comment::modelSession

    ttk::frame $w.content -padding 10
    pack $w.content -fill both -expand 1

    ttk::label $w.content.info -text \
        "Configure your LLM provider and API key(s).\nEach provider keeps its own key and model, so you can pick a different one above at any time without losing the settings you already have.\nKeys are stored locally on your machine only.\nOK saves these settings to your options file." \
        -wraplength 420 -justify left
    pack $w.content.info -anchor w -pady {0 10}

    # Preset row: a saved set of the coach settings (provider, endpoint, model,
    # reasoning effort, total time limit, reply timeout). Applying one fills the
    # fields below; no preset is marked active.
    ttk::frame $w.content.presets
    pack $w.content.presets -anchor w -fill x -pady {0 10}
    ttk::label $w.content.presets.lbl -text [::auto_comment::t CoachPresetLabel "Preset:"]
    pack $w.content.presets.lbl -side left -padx {0 6}
    set ::auto_comment::selectedPreset ""
    set ::auto_comment::presetEditTarget ""
    ttk::combobox $w.content.presets.combo -width 22 -state readonly \
        -textvariable ::auto_comment::selectedPreset \
        -values [::auto_comment::presetNames]
    pack $w.content.presets.combo -side left -padx {0 6}
    bind $w.content.presets.combo <<ComboboxSelected>> \
        [list ::auto_comment::presetChosen $w]
    ttk::button $w.content.presets.save \
        -text [::auto_comment::t CoachPresetSaveAs "Save as..."] \
        -command [list ::auto_comment::presetSaveAs $w]
    pack $w.content.presets.save -side left -padx 2
    ttk::button $w.content.presets.update \
        -text [::auto_comment::t CoachPresetUpdate "Update"] \
        -command [list ::auto_comment::presetUpdateButton $w]
    pack $w.content.presets.update -side left -padx 2
    ttk::button $w.content.presets.delete \
        -text [::auto_comment::t CoachPresetDelete "Delete"] \
        -command [list ::auto_comment::presetDeleteButton $w]
    pack $w.content.presets.delete -side left -padx 2

    # Provider selector
    ttk::label $w.content.provlbl -text "LLM Provider:"
    pack $w.content.provlbl -anchor w
    # The combo shows a label and the options file keeps the id: see
    # providerLabel. Without the label the two Ollama channels read as
    # "local" and "ollama", which is the same product twice.
    ttk::combobox $w.content.provider \
        -values [::auto_comment::providerLabels] -state readonly -width 28
    pack $w.content.provider -anchor w -pady {0 10}
    bind $w.content.provider <<ComboboxSelected>> \
        [list ::auto_comment::chooseProvider $w]

    # Two time limits for every provider, and they answer different questions.
    # The total time limit bounds the whole request (No limit is 0); the reply
    # timeout only fires when nothing at all has arrived for that many minutes
    # (0 turns it off).
    ttk::frame $w.content.limits
    pack $w.content.limits -anchor w -fill x -pady {0 10}
    ttk::label $w.content.limits.ceilingLbl \
        -text [::auto_comment::t CoachRequestCeilingLabel "Total time limit (seconds):"]
    grid $w.content.limits.ceilingLbl -row 0 -column 0 -columnspan 2 -sticky w
    ttk::entry $w.content.limits.ceiling -width 8 \
        -textvariable ::auto_comment::requestCeiling
    grid $w.content.limits.ceiling -row 1 -column 0 -sticky w -pady {2 0}
    bind $w.content.limits.ceiling <KeyRelease> [list ::auto_comment::presetSelectionClear $w]
    bind $w.content.limits.ceiling <FocusOut> [list ::auto_comment::presetSelectionClear $w]
    ttk::checkbutton $w.content.limits.nolimit \
        -text [::auto_comment::t CoachCeilingNoLimit "No limit"] \
        -variable ::auto_comment::ceilingNoLimit \
        -command [list ::auto_comment::toggleCeilingAndClear $w]
    grid $w.content.limits.nolimit -row 1 -column 1 -sticky w -padx {12 0}
    ttk::label $w.content.limits.ceilingHint -justify left -wraplength 420 \
        -text [::auto_comment::t CoachRequestCeilingHint "The whole request is stopped after this long, even while it is still answering. No limit lets a slow model finish however long it needs."]
    grid $w.content.limits.ceilingHint -row 2 -column 0 -columnspan 2 -sticky w -pady {4 0}
    ttk::label $w.content.limits.idleLbl \
        -text [::auto_comment::t CoachIdleTimeoutLabel "Give up after no reply for (minutes):"]
    grid $w.content.limits.idleLbl -row 3 -column 0 -columnspan 2 -sticky w -pady {8 0}
    ttk::entry $w.content.limits.idle -width 6 \
        -textvariable ::auto_comment::idleTimeout
    grid $w.content.limits.idle -row 4 -column 0 -sticky w -pady {2 0}
    bind $w.content.limits.idle <KeyRelease> [list ::auto_comment::presetSelectionClear $w]
    bind $w.content.limits.idle <FocusOut> [list ::auto_comment::presetSelectionClear $w]
    ttk::label $w.content.limits.idleHint -justify left -wraplength 420 \
        -text [::auto_comment::t CoachIdleTimeoutHint "If no data arrives for this many minutes the request is stopped and retried (0 turns it off). The total time limit above can still stop a reply that is still arriving."]
    grid $w.content.limits.idleHint -row 5 -column 0 -columnspan 2 -sticky w -pady {4 0}

    # --- none ---
    ttk::label $w.content.note -justify left -wraplength 420 -text \
        "No model selected.\nGame comments are written without AI prose; the review itself still runs."

    # --- Local (Ollama-style) ---
    ttk::labelframe $w.content.local -text "Local model" -padding 10
    ttk::label $w.content.local.urllbl -text "Endpoint:"
    pack $w.content.local.urllbl -anchor w
    ttk::entry $w.content.local.url -width 50 -textvariable ::auto_comment::localUrl
    pack $w.content.local.url -fill x -pady {0 5}
    bind $w.content.local.url <FocusOut> [list ::auto_comment::settingsChanged $w]
    bind $w.content.local.url <Return>   [list ::auto_comment::settingsChanged $w]
    ttk::label $w.content.local.hint -justify left -wraplength 420 -text \
        "Works with Ollama, LM Studio and any server that answers /api/chat. No key and no GPU required: a small model is enough."
    pack $w.content.local.hint -anchor w
    ttk::label $w.content.local.modellbl -text "Model:"
    pack $w.content.local.modellbl -anchor w
    ttk::combobox $w.content.local.model -width 30 -textvariable ::auto_comment::localModel \
        -values [::auto_comment::modelChoices local]
    pack $w.content.local.model -anchor w -pady {0 5}
    bind $w.content.local.model <<ComboboxSelected>> [list ::auto_comment::modelChanged $w]
    bind $w.content.local.model <Return> [list ::auto_comment::modelChanged $w]
    bind $w.content.local.model <FocusOut> [list ::auto_comment::modelChanged $w]
    ttk::label $w.content.local.models -text "" -justify left -wraplength 420
    pack $w.content.local.models -anchor w
    ttk::frame $w.content.local.effortbox
    pack $w.content.local.effortbox -anchor w -fill x -pady {0 5}

    # --- Ollama Cloud ---
    # Its own section, not a preset of the OpenAI-compatible one: the base URL is
    # the thing users get wrong (the native API lives under /api, the
    # OpenAI-compatible one under /v1), so it is not a field at all here.
    ttk::labelframe $w.content.ollama -text "Ollama Cloud" -padding 10
    ttk::label $w.content.ollama.keylbl -text "API key:"
    pack $w.content.ollama.keylbl -anchor w
    ttk::entry $w.content.ollama.key -width 50 -textvariable ::auto_comment::ollamaKey -show "*"
    pack $w.content.ollama.key -fill x -pady {0 5}
    bind $w.content.ollama.key <FocusOut> [list ::auto_comment::settingsChanged $w]
    bind $w.content.ollama.key <Return>   [list ::auto_comment::settingsChanged $w]
    ttk::label $w.content.ollama.modellbl -text "Model:"
    pack $w.content.ollama.modellbl -anchor w
    ttk::combobox $w.content.ollama.model -width 30 -textvariable ::auto_comment::ollamaModel \
        -values [::auto_comment::modelChoices ollama]
    pack $w.content.ollama.model -anchor w -pady {0 5}
    bind $w.content.ollama.model <<ComboboxSelected>> [list ::auto_comment::modelChanged $w]
    bind $w.content.ollama.model <Return> [list ::auto_comment::modelChanged $w]
    bind $w.content.ollama.model <FocusOut> [list ::auto_comment::modelChanged $w]
    ttk::label $w.content.ollama.models -text "" -justify left -wraplength 420
    pack $w.content.ollama.models -anchor w
    ttk::frame $w.content.ollama.effortbox
    pack $w.content.ollama.effortbox -anchor w -fill x -pady {0 5}
    ttk::button $w.content.ollama.open -text "Get an Ollama Key" -command [list openURL $::auto_comment::ollamaKeyUrl]
    pack $w.content.ollama.open -anchor w -pady {0 5}
    ttk::label $w.content.ollama.hint -justify left -wraplength 420 -text \
        "Ollama's hosted models, including the ones too large to run locally. Requests go to https://ollama.com/api/chat; the key comes from your Ollama account."
    pack $w.content.ollama.hint -anchor w

    # --- OpenAI-compatible ---
    ttk::labelframe $w.content.openai -text "Cloud / OpenAI-compatible" -padding 10
    ttk::label $w.content.openai.urllbl -text "Endpoint:"
    pack $w.content.openai.urllbl -anchor w
    ttk::entry $w.content.openai.url -width 50 -textvariable ::auto_comment::openaiUrl
    pack $w.content.openai.url -fill x -pady {0 5}
    bind $w.content.openai.url <FocusOut> [list ::auto_comment::settingsChanged $w]
    bind $w.content.openai.url <Return>   [list ::auto_comment::settingsChanged $w]
    ttk::label $w.content.openai.hint -justify left -wraplength 420 -text \
        "DeepSeek, Gemini's compatibility endpoint, vLLM, a gateway: anything that speaks /v1/chat/completions. Either the base URL or the full endpoint can be pasted."
    pack $w.content.openai.hint -anchor w
    ttk::label $w.content.openai.keylbl -text "API key (leave empty if the endpoint needs none):"
    pack $w.content.openai.keylbl -anchor w
    ttk::entry $w.content.openai.key -width 50 -textvariable ::auto_comment::openaiKey -show "*"
    pack $w.content.openai.key -fill x -pady {0 5}
    bind $w.content.openai.key <FocusOut> [list ::auto_comment::settingsChanged $w]
    bind $w.content.openai.key <Return>   [list ::auto_comment::settingsChanged $w]
    ttk::label $w.content.openai.modellbl -text "Model:"
    pack $w.content.openai.modellbl -anchor w
    ttk::combobox $w.content.openai.model -width 30 -textvariable ::auto_comment::openaiModel \
        -values [::auto_comment::modelChoices openai]
    pack $w.content.openai.model -anchor w -pady {0 5}
    bind $w.content.openai.model <<ComboboxSelected>> [list ::auto_comment::modelChanged $w]
    bind $w.content.openai.model <Return> [list ::auto_comment::modelChanged $w]
    bind $w.content.openai.model <FocusOut> [list ::auto_comment::modelChanged $w]
    ttk::label $w.content.openai.models -text "" -justify left -wraplength 420
    pack $w.content.openai.models -anchor w
    ttk::frame $w.content.openai.effortbox
    pack $w.content.openai.effortbox -anchor w -fill x -pady {0 5}

    # --- OpenCode Console ---
    ttk::labelframe $w.content.opencode -text "OpenCode Console" -padding 10
    ttk::label $w.content.opencode.keylbl -text "API key:"
    pack $w.content.opencode.keylbl -anchor w
    ttk::entry $w.content.opencode.key -width 50 -textvariable ::auto_comment::opencodeKey -show "*"
    pack $w.content.opencode.key -fill x -pady {0 5}
    bind $w.content.opencode.key <FocusOut> [list ::auto_comment::settingsChanged $w]
    bind $w.content.opencode.key <Return>   [list ::auto_comment::settingsChanged $w]
    ttk::label $w.content.opencode.modellbl -text "Model:"
    pack $w.content.opencode.modellbl -anchor w
    ttk::combobox $w.content.opencode.model -width 30 -textvariable ::auto_comment::opencodeModel \
        -values [::auto_comment::modelChoices opencode]
    pack $w.content.opencode.model -anchor w -pady {0 5}
    bind $w.content.opencode.model <<ComboboxSelected>> [list ::auto_comment::modelChanged $w]
    bind $w.content.opencode.model <Return> [list ::auto_comment::modelChanged $w]
    bind $w.content.opencode.model <FocusOut> [list ::auto_comment::modelChanged $w]
    ttk::label $w.content.opencode.models -text "" -justify left -wraplength 420
    pack $w.content.opencode.models -anchor w
    ttk::frame $w.content.opencode.effortbox
    pack $w.content.opencode.effortbox -anchor w -fill x -pady {0 5}
    ttk::button $w.content.opencode.open -text "Get an API Key" -command {
        openURL "https://opencode.ai/console"
    }
    pack $w.content.opencode.open -anchor w -pady {0 5}
    ttk::label $w.content.opencode.hint -justify left -wraplength 420 -text \
        "OpenCode's model gateway: paid models or a Go plan. Free models only answer OpenCode itself, so they are not listed. Only chat-completions models work here; copy any other model id from the console."
    pack $w.content.opencode.hint -anchor w

    # --- Phoenix Grove ---
    ttk::labelframe $w.content.pgs -text "Phoenix Grove" -padding 10
    ttk::label $w.content.pgs.keylbl -text "API key:"
    pack $w.content.pgs.keylbl -anchor w
    ttk::entry $w.content.pgs.key -width 50 -textvariable ::auto_comment::pgsKey -show "*"
    pack $w.content.pgs.key -fill x -pady {0 5}
    bind $w.content.pgs.key <FocusOut> [list ::auto_comment::settingsChanged $w]
    bind $w.content.pgs.key <Return>   [list ::auto_comment::settingsChanged $w]
    ttk::label $w.content.pgs.modellbl -text "Model:"
    pack $w.content.pgs.modellbl -anchor w
    ttk::combobox $w.content.pgs.model -width 30 -textvariable ::auto_comment::pgsModel \
        -values [::auto_comment::modelChoices pgs]
    pack $w.content.pgs.model -anchor w -pady {0 5}
    bind $w.content.pgs.model <<ComboboxSelected>> [list ::auto_comment::modelChanged $w]
    bind $w.content.pgs.model <Return> [list ::auto_comment::modelChanged $w]
    bind $w.content.pgs.model <FocusOut> [list ::auto_comment::modelChanged $w]
    ttk::label $w.content.pgs.models -text "" -justify left -wraplength 420
    pack $w.content.pgs.models -anchor w
    ttk::frame $w.content.pgs.effortbox
    pack $w.content.pgs.effortbox -anchor w -fill x -pady {0 5}
    ttk::button $w.content.pgs.open -text "Phoenix Grove Docs" -command [list openURL $::auto_comment::pgsDocsUrl]
    pack $w.content.pgs.open -anchor w -pady {0 5}
    ttk::label $w.content.pgs.hint -justify left -wraplength 420 -text \
        "Phoenix Grove's API: OpenAI-compatible chat completions at https://api.pgsgrove.com/v1, with its own key and model. The model list comes from the API; the reasoning effort control offers its documented scale and notes the models its reference names."
    pack $w.content.pgs.hint -anchor w

    # --- Gemini section ---
    ttk::labelframe $w.content.gemini -text "Google Gemini" -padding 10
    pack $w.content.gemini -fill x -pady {0 10}

    ttk::label $w.content.gemini.keylbl -text "API Key:"
    pack $w.content.gemini.keylbl -anchor w
    ttk::entry $w.content.gemini.key -width 50 -textvariable ::auto_comment::apiKey
    pack $w.content.gemini.key -fill x -pady {0 5}
    bind $w.content.gemini.key <FocusOut> [list ::auto_comment::settingsChanged $w]
    bind $w.content.gemini.key <Return>   [list ::auto_comment::settingsChanged $w]

    ttk::label $w.content.gemini.modellbl -text "Model:"
    pack $w.content.gemini.modellbl -anchor w
    ttk::combobox $w.content.gemini.model -width 30 -textvariable ::auto_comment::model \
        -values [::auto_comment::modelChoices gemini]
    pack $w.content.gemini.model -anchor w -pady {0 5}
    bind $w.content.gemini.model <<ComboboxSelected>> [list ::auto_comment::modelChanged $w]
    bind $w.content.gemini.model <Return> [list ::auto_comment::modelChanged $w]
    bind $w.content.gemini.model <FocusOut> [list ::auto_comment::modelChanged $w]
    ttk::label $w.content.gemini.models -text "" -justify left -wraplength 420
    pack $w.content.gemini.models -anchor w
    ttk::frame $w.content.gemini.effortbox
    pack $w.content.gemini.effortbox -anchor w -fill x -pady {0 5}

    ttk::button $w.content.gemini.open -text "Get Gemini Key" -command {
        openURL "https://aistudio.google.com/apikey"
    }
    pack $w.content.gemini.open -anchor w

    # --- DeepSeek section ---
    ttk::labelframe $w.content.deepseek -text "DeepSeek" -padding 10
    pack $w.content.deepseek -fill x -pady {0 10}

    ttk::label $w.content.deepseek.keylbl -text "API Key:"
    pack $w.content.deepseek.keylbl -anchor w
    ttk::entry $w.content.deepseek.key -width 50 -textvariable ::auto_comment::deepseekApiKey
    pack $w.content.deepseek.key -fill x -pady {0 5}
    bind $w.content.deepseek.key <FocusOut> [list ::auto_comment::settingsChanged $w]
    bind $w.content.deepseek.key <Return>   [list ::auto_comment::settingsChanged $w]

    ttk::label $w.content.deepseek.modellbl -text "Model:"
    pack $w.content.deepseek.modellbl -anchor w
    ttk::combobox $w.content.deepseek.model -width 30 -textvariable ::auto_comment::deepseekModel \
        -values [::auto_comment::modelChoices deepseek]
    pack $w.content.deepseek.model -anchor w -pady {0 5}
    bind $w.content.deepseek.model <<ComboboxSelected>> [list ::auto_comment::modelChanged $w]
    bind $w.content.deepseek.model <Return> [list ::auto_comment::modelChanged $w]
    bind $w.content.deepseek.model <FocusOut> [list ::auto_comment::modelChanged $w]
    ttk::label $w.content.deepseek.models -text "" -justify left -wraplength 420
    pack $w.content.deepseek.models -anchor w
    ttk::frame $w.content.deepseek.effortbox
    pack $w.content.deepseek.effortbox -anchor w -fill x -pady {0 5}

    ttk::button $w.content.deepseek.open -text "Get DeepSeek Key" -command {
        openURL "https://platform.deepseek.com/api_keys"
    }
    pack $w.content.deepseek.open -anchor w

    ::auto_comment::syncProviderCombo $w.content.provider
    ::auto_comment::syncProviderSections $w
    ::auto_comment::loadLimitFields $w
    ::auto_comment::buildEffortField $w $::auto_comment::provider
    ::auto_comment::autoLoadModels $w $::auto_comment::provider
    return $w
}

# ::auto_comment::cleanupText
#   Post-processes LLM output: strips markdown, fixes move notation.
#
proc ::auto_comment::cleanupText {text} {
    # Strip any markdown bold/italic markers the LLM might include
    set text [regsub -all {\*\*([^*]+)\*\*} $text {\1}]
    set text [regsub -all {\*([^*]+)\*} $text {\1}]
    # Fix capitalized pawn moves: A6->a6, C5->c5, etc.
    # One pass per file letter avoids unsafe subst with command substitution.
    foreach cap {A B C D E F G H} {
        set low [string tolower $cap]
        set text [regsub -all "(\[^a-zA-Z\])${cap}(\[1-8\])" $text "\\1${low}\\2"]
    }
    # Determine piece-letter set for case normalization.
    # English defaults to bknqr. For translated-piece languages, derive from transPieces.
    set pieceLetters "bknqr"
    if {$::language ne "E" && $::translatePieces && [info exists ::transPieces($::language)]} {
        set pieceLetters ""
        foreach {eng loc} $::transPieces($::language) {
            if {$eng in {K Q R B N}} {
                set lower [string tolower $loc]
                if {[string length $lower] == 1 && [string is ascii -strict $lower] && [string is alpha -strict $lower]} {
                    append pieceLetters $lower
                }
            }
        }
        if {$pieceLetters eq ""} {
            set pieceLetters "bknqr"
        }
    }

    # Fix lowercase piece moves (nf3->Nf3) and captures (nxf3->Nxf3).
    # One pass per piece letter avoids unsafe subst with command substitution.
    foreach letter [split $pieceLetters ""] {
        set upper [string toupper $letter]
        # Non-letter context before the piece letter
        set text [regsub -all "(\[^a-zA-Z\])${letter}(\[a-h\]\[1-8\])" $text "\\1${upper}\\2"]
        set text [regsub -all "(\[^a-zA-Z\])${letter}(x\[a-h\]\[1-8\])" $text "\\1${upper}\\2"]
        # Start-of-string context
        set text [regsub "^${letter}(\[a-h\]\[1-8\])" $text "${upper}\\1"]
        set text [regsub "^${letter}(x\[a-h\]\[1-8\])" $text "${upper}\\1"]
    }

    # Safety net: convert any remaining English piece letters in move patterns
    # to local notation. This catches cases where the LLM echoes English SAN
    # despite being told to use local notation.
    if {$::language ne "E" && $::translatePieces && [info exists ::transPieces($::language)]} {
        foreach {eng loc} $::transPieces($::language) {
            if {$eng in {K Q R B N} && $eng ne $loc} {
                # Match: PieceLetter + optional disambiguation (file or rank)
                #        + optional 'x' + file + rank
                # E.g.: Nc3, Nxc3, Nbc3, N1c3, Nbxc3
                set pat "(^|\[^a-zA-Z\])${eng}(\[a-h1-8\]?x?\[a-h\]\[1-8\])"
                set text [regsub -all $pat $text "\\1${loc}\\2"]
            }
        }
    }

    return [string trim $text]
}

# ::auto_comment::escapeJson
#   Escapes a string for embedding inside a JSON string value.
#
proc ::auto_comment::escapeJson {str} {
    return [string map {
        "\\" "\\\\"
        "\"" "\\\""
        "\n" "\\n"
        "\r" "\\r"
        "\t" "\\t"
    } $str]
}

# ::auto_comment::geminiModelsUrl
#   The model-list request, page size included: the warning shows this URL, and
#   the base alone would name a request that was never made.
proc ::auto_comment::geminiModelsUrl {} {
    return "$::auto_comment::geminiApiBase?pageSize=200"
}

# ::auto_comment::geminiModelCmd
#   The curl command that asks Gemini for its model list. Returns {cmd authfile}:
#   the key goes in a private curl config file, never in argv where ps shows it
#   to every user on the machine.
proc ::auto_comment::geminiModelCmd {} {
    set url [::auto_comment::geminiModelsUrl]
    set cmd [list curl -s --max-time 15 --connect-timeout 4]
    set authfile ""
    if {$::auto_comment::apiKey ne ""} {
        if {[::auto_comment::cleartextKeyError $url $::auto_comment::apiKey] eq ""} {
            if {![catch {set authfile [::auto_comment::writeCurlConfig \
                    "x-goog-api-key: $::auto_comment::apiKey"]} err]} {
                lappend cmd --config $authfile
            } else {
                ::auto_comment::logDebug "Auto Comment: cannot write the auth file: $err"
            }
        } else {
            ::auto_comment::logDebug "Auto Comment: not sending the API key to $url: not https"
        }
    }
    lappend cmd $url
    return [dict create cmd $cmd authfile $authfile]
}

# ::auto_comment::geminiModelsFrom
#   The model names in a Gemini list response, without the "models/" prefix and
#   without the models generateContent cannot use, or {} when the body is not one.
proc ::auto_comment::geminiModelsFrom {raw} {
    set models {}
    foreach {- name} [regexp -all -inline {"name"\s*:\s*"models/([^"]+)"} $raw] {
        # Only the text-generation models are relevant for generateContent.
        if {[string match "*gemini*" $name]} {
            lappend models $name
        }
    }
    return [lsort -dictionary $models]
}

# ::auto_comment::fetchGeminiModels
#   Queries the Gemini API for the current list of available models.
#   Returns a list of model names (without the "models/" prefix), or {} on failure.
proc ::auto_comment::fetchGeminiModels {} {
    set req [::auto_comment::geminiModelCmd]
    set result ""
    set code [catch {exec {*}[dict get $req cmd] 2>@1} result]
    if {[dict get $req authfile] ne ""} {
        catch { file delete -force [dict get $req authfile] }
    }
    if {$code} {
        ::auto_comment::logDebug "Auto Comment: fetchGeminiModels curl error: $result"
        return {}
    }
    return [::auto_comment::geminiModelsFrom $result]
}

# ::auto_comment::fetchGeminiModelsAsync
#   fetchGeminiModels on the event loop; callback is called with the same list.
proc ::auto_comment::fetchGeminiModelsAsync {callback} {
    set req [::auto_comment::geminiModelCmd]
    ::auto_comment::curlAsync [dict get $req cmd] [list \
        ::auto_comment::modelsByCallback $callback ::auto_comment::geminiModelsFrom \
        [dict get $req authfile]]
}

# ::auto_comment::modelsByCallback
#   Answer a model-list fetch: a failed curl is the empty list, an answer is
#   whatever parse makes of its output. The request's private auth file is
#   removed once the child has finished.
proc ::auto_comment::modelsByCallback {callback parse authfile ok raw} {
    if {$authfile ne ""} { catch { file delete -force $authfile } }
    if {!$ok} {
        {*}$callback {}
        return
    }
    {*}$callback [{*}$parse $raw]
}

# ::auto_comment::deepseekModelCmd
#   The curl command that asks DeepSeek for its model list. Returns {cmd authfile}:
#   the key rides in a private config file only when the endpoint is not one that
#   would leak it in cleartext, never in argv.
proc ::auto_comment::deepseekModelCmd {} {
    set url "$::auto_comment::deepseekApiBase/models"
    set cmd [list curl -s --max-time 15 --connect-timeout 4]
    set authfile ""
    if {[::auto_comment::cleartextKeyError $url $::auto_comment::deepseekApiKey] eq ""} {
        if {![catch {set authfile [::auto_comment::writeCurlConfig \
                "Authorization: Bearer $::auto_comment::deepseekApiKey"]} err]} {
            lappend cmd --config $authfile
        } else {
            ::auto_comment::logDebug "Auto Comment: cannot write the auth file: $err"
        }
    } else {
        ::auto_comment::logDebug "Auto Comment: not sending the API key to $url: not https"
    }
    lappend cmd $url
    return [dict create cmd $cmd authfile $authfile]
}

# ::auto_comment::deepseekModelsFrom
#   The model ids in a DeepSeek list response, or {} when the body is not one.
proc ::auto_comment::deepseekModelsFrom {raw} {
    set models {}
    foreach {- id} [regexp -all -inline {"id"\s*:\s*"([^"]+)"} $raw] {
        lappend models $id
    }
    return [lsort -dictionary $models]
}

# ::auto_comment::fetchDeepSeekModels
#   Queries the DeepSeek API for the current list of available models.
#   Returns a list of model ids, or {} on failure.
proc ::auto_comment::fetchDeepSeekModels {} {
    set req [::auto_comment::deepseekModelCmd]
    set result ""
    set code [catch {exec {*}[dict get $req cmd] 2>@1} result]
    if {[dict get $req authfile] ne ""} {
        catch { file delete -force [dict get $req authfile] }
    }
    if {$code} {
        ::auto_comment::logDebug "Auto Comment: fetchDeepSeekModels curl error: $result"
        return {}
    }
    return [::auto_comment::deepseekModelsFrom $result]
}

# ::auto_comment::fetchDeepSeekModelsAsync
#   fetchDeepSeekModels on the event loop; callback is called with the same list.
proc ::auto_comment::fetchDeepSeekModelsAsync {callback} {
    set req [::auto_comment::deepseekModelCmd]
    ::auto_comment::curlAsync [dict get $req cmd] [list \
        ::auto_comment::modelsByCallback $callback ::auto_comment::deepseekModelsFrom \
        [dict get $req authfile]]
}

# ::auto_comment::modelListTargets
#   Where to look for a model list, as a flat list of alternating url and regex
#   pairs. Split out of fetchUrlModels so the shape can be checked without a
#   network: "foreach {target re}" flattens, so each field is its own element.
proc ::auto_comment::modelListTargets {base {modelsUrl ""}} {
    # A flat list of alternating url and regex: "foreach {target re}" reads it,
    # so lappend each field separately. A list of two-element lists would make
    # the whole pair one target and the request would go to a nonsense URL.
    if {$modelsUrl ne ""} {
        # An explicit URL wins: a gateway's model list is not always a child of
        # its chat root (OpenCode serves .../inference/v1/models while chat lives
        # under .../inference/openai/v1/...).
        return [list $modelsUrl {"id"\s*:\s*"([^"]+)"}]
    }
    set base [::auto_comment::baseUrl $base]
    if {$base eq ""} { return {} }
    return [list [::auto_comment::modelsUrl $base] {"id"\s*:\s*"([^"]+)"} \
                 "$base/api/tags"              {"name"\s*:\s*"([^"]+)"}]
}

# ::auto_comment::targetUrls
#   The URLs modelListTargets would ask, as a plain list. loadModels reports
#   these on failure, and taking them from the same function means the reported
#   list cannot drift from the attempted one.
proc ::auto_comment::targetUrls {base} {
    set urls {}
    foreach {target re} [::auto_comment::modelListTargets $base] { lappend urls $target }
    return $urls
}

# ::auto_comment::fetchUrlModels
#   Ask an endpoint what models it has. /v1/models first (OpenAI-compatible),
#   then Ollama's /api/tags for a server that only speaks the native API. Model
#   lists include embedding models, so the caller must let the user choose.
#   A redirect is followed: a base typed as "http://host/v1" answers on its
#   https form, and the model list is how the user finds that out.
proc ::auto_comment::fetchUrlModels {base key {modelsUrl ""}} {
    set ids {}
    foreach {target re} [::auto_comment::modelListTargets $base $modelsUrl] {
        set req [::auto_comment::urlModelCmd $target $key]
        set raw ""
        set failed [catch {exec {*}[dict get $req cmd] 2>@1} raw]
        set authfile [dict get $req authfile]
        if {$authfile ne ""} { catch {file delete -force $authfile} }
        if {$failed} { continue }
        foreach {all id} [regexp -all -inline $re $raw] { lappend ids $id }
        if {[llength $ids]} { break }
    }
    return [lsort -unique $ids]
}

# ::auto_comment::urlModelCmd
#   The curl command for one model-list target, with the auth file it reads the
#   key from, as a dict {cmd ... authfile ...}. The caller deletes the auth file
#   when the request is over; the key never rides in argv.
proc ::auto_comment::urlModelCmd {target key} {
    set cmd [list curl -s -L --max-time 10 --connect-timeout 4 \
        -H {Accept: application/json}]
    # A keyed request must not be redirected down to cleartext; the key is only
    # attached to https or loopback targets.
    if {[regexp -nocase {^https://} $target]} { lappend cmd --proto-redir =https }
    set authfile ""
    if {$key ne ""} {
        # the key only rides an https (or loopback) connection, and never
        # rides in argv
        if {[::auto_comment::cleartextKeyError $target $key] eq ""} {
            if {![catch {set authfile [::auto_comment::writeCurlConfig \
                    "Authorization: Bearer $key"]} err]} {
                lappend cmd --config $authfile
            } else {
                ::auto_comment::logDebug "Auto Comment: cannot write the auth file: $err"
            }
        } else {
            ::auto_comment::logDebug "Auto Comment: not sending the API key to $target: not https"
        }
    }
    lappend cmd $target
    return [dict create cmd $cmd authfile $authfile]
}

# ::auto_comment::curlAsync
#   Run a curl command as a child process and read its stdout on the event loop,
#   the pipe pattern queryAsync uses. Shared by the model-list fetchers and the
#   /api/show request, so callback is called once with `callback ok raw`: ok is
#   1 when curl exited cleanly and raw is what it printed. Returns "" when the
#   child could not be started.
proc ::auto_comment::curlAsync {cmd callback} {
    if {[catch {set chan [open [list | {*}$cmd 2>@1] r]} err]} {
        after 0 [list {*}$callback 0 $err]
        return ""
    }
    # Both answers are UTF-8 JSON whatever this system's encoding is.
    fconfigure $chan -blocking 0 -buffering none -encoding utf-8
    if {![info exists ::auto_comment::curlPipeSeq]} {
        set ::auto_comment::curlPipeSeq 0
    }
    incr ::auto_comment::curlPipeSeq
    set token "curl$::auto_comment::curlPipeSeq"
    set ::auto_comment::curlPipe($token) [dict create chan $chan out "" \
        callback $callback]
    fileevent $chan readable [list ::auto_comment::curlAsyncRead $token]
    return $token
}

# ::auto_comment::curlAsyncRead
#   A readable event on a model-list or /api/show curl pipe: collect stdout
#   until EOF, then close the child and hand its exit state and output to the
#   callback.
proc ::auto_comment::curlAsyncRead {token} {
    if {![info exists ::auto_comment::curlPipe($token)]} { return }
    set st $::auto_comment::curlPipe($token)
    set chan [dict get $st chan]
    dict append st out [read $chan]
    if {![eof $chan]} {
        set ::auto_comment::curlPipe($token) $st
        return
    }
    fileevent $chan readable {}
    # close on a non-blocking pipeline channel discards the child's exit
    # status, so a curl that failed (no host, --fail, timeout) would read as a
    # clean empty answer. The child has closed its stdout; switching back to
    # blocking for the close makes Tcl wait for it and report a non-zero exit.
    fconfigure $chan -blocking 1
    set ok [expr {![catch {close $chan}]}]
    set out [dict get $st out]
    set callback [dict get $st callback]
    unset ::auto_comment::curlPipe($token)
    {*}$callback $ok $out
    return
}

# ::auto_comment::fetchUrlModelsAsync
#   fetchUrlModels without blocking the event loop: the same targets are tried
#   in order and callback is called once with the models list of the first
#   target that lists any, or with {} when none does.
proc ::auto_comment::fetchUrlModelsAsync {base key callback {modelsUrl ""}} {
    ::auto_comment::urlModelsStep \
        [::auto_comment::modelListTargets $base $modelsUrl] $key $callback
}

# ::auto_comment::urlModelsStep
#   Try the first target left in the list; its request is asynchronous.
proc ::auto_comment::urlModelsStep {targets key callback} {
    if {[llength $targets] == 0} {
        {*}$callback {}
        return
    }
    set target [lindex $targets 0]
    set re [lindex $targets 1]
    set req [::auto_comment::urlModelCmd $target $key]
    ::auto_comment::curlAsync [dict get $req cmd] [list \
        ::auto_comment::urlModelsAnswered [lrange $targets 2 end] $key $callback \
        $re [dict get $req authfile]]
}

# ::auto_comment::urlModelsAnswered
#   One target answered (or failed): its auth file goes, and the models go to
#   the callback when there are any, otherwise the next target is tried.
proc ::auto_comment::urlModelsAnswered {rest key callback re authfile ok raw} {
    if {$authfile ne ""} { catch { file delete -force $authfile } }
    if {$ok} {
        set ids {}
        foreach {all id} [regexp -all -inline $re $raw] { lappend ids $id }
        if {[llength $ids]} {
            {*}$callback [lsort -unique $ids]
            return
        }
    }
    ::auto_comment::urlModelsStep $rest $key $callback
}

# ::auto_comment::chatCompletionsOnly
#   Drop the models an OpenAI-compatible gateway serves through another API
#   family, because /chat/completions cannot reach them: GPT and Grok are
#   Responses, Claude and most Qwen are Messages, Jev is SystemOne. The live
#   model list does not say which family a model is on, so this keys on the
#   documented table (opencode.ai/v2/docs/console/models). It fails open: an
#   unknown new model stays in the list.
#
#   The free tier is dropped as well: those models answer OpenCode itself and
#   return 403 to any other client, key or no key.
proc ::auto_comment::chatCompletionsOnly {ids} {
    set out {}
    foreach id $ids {
        if {$id in {test big-pickle}} { continue }
        if {[string match "*-free" $id]} { continue }
        if {[regexp {^(gpt-|claude-|gemini-|grok-|muse-|jev-)} $id]} { continue }
        if {[string match "qwen*" $id] && $id ne "qwen3.8-max"} { continue }
        lappend out $id
    }
    return $out
}

# ::auto_comment::parseOllamaTags
#   Model ids out of an /api/tags response, keeping only the ones that can
#   answer a chat request. Every entry carries a capabilities list, and a model
#   without "completion" (clef:27b is decision/vision only) would only produce a
#   failed request - /v1/models listed it anyway, with nothing to filter on.
#
#   The array is split into entries by the key every entry starts with, and the
#   name and the capabilities are read from each entry on its own. One regexp
#   spanning from a name to its capabilities does not work here: Tcl's regexp
#   prefers the longest overall match, so the first name was paired with the
#   last capabilities and every model in between was lost.
proc ::auto_comment::parseOllamaTags {raw} {
    set starts {}
    set pos 0
    # Split at the name key rather than at the object's opening brace: the
    # document's whitespace and its key order are not significant, and relying
    # on "name" being the first property sent a valid response to the all-names
    # fallback, where the capabilities filter does not run.
    while {[regexp -indices -start $pos {"name"\s*:\s*"} $raw m]} {
        lappend starts [lindex $m 0]
        set pos [expr {[lindex $m 1] + 1}]
    }
    set chat {}
    set recognised 0
    set n 0
    foreach start $starts {
        incr n
        if {$n < [llength $starts]} {
            set end [expr {[lindex $starts $n] - 1}]
        } else {
            set end [string length $raw]
        }
        set entry [string range $raw $start $end]
        if {![regexp {"name"\s*:\s*"([^"]+)"} $entry -> name]} { continue }
        incr recognised
        # an entry with no capabilities (an older server) is kept: the list is
        # the only way to find a model, and a wrong entry fails loudly
        if {[regexp {"capabilities"\s*:\s*\[([^\]]*)\]} $entry -> caps] \
                && [string first "completion" $caps] < 0} {
            continue
        }
        lappend chat $name
    }
    if {$recognised == 0} {
        # No entry could be read at all (a shape this parser does not split, for
        # example JSON with a space after the colon): keep every name rather
        # than showing an empty list. A model that was read and then filtered
        # out must not come back here - the filter exists so it is not offered.
        foreach {_ name} [regexp -all -inline {"name"\s*:\s*"([^"]+)"} $raw] {
            lappend chat $name
        }
    }
    return [lsort -dictionary [lsort -unique $chat]]
}

# ::auto_comment::fetchTagModels
#   Ask an Ollama-style server for its native model list, keeping the models that
#   can chat. `apiRoot` is the native API root ("https://ollama.com/api",
#   "http://localhost:11434/api"), and the request goes to its /tags.
#   Returns {answered models}: `answered` is 0 when the request failed, so a
#   caller can tell a server that does not serve that path (LM Studio, vLLM, a
#   gateway) from an Ollama with nothing able to answer.
#
#   Both Ollama channels use this (the dialog through fetchTagModelsAsync): the
#   local one speaks the same native API as the hosted one, and the native list
#   is the only one that says which models can chat. /v1/models lists an
#   embedding model (nomic-embed-text) exactly like a chat model, and offering
#   it only produces a failed request.
proc ::auto_comment::fetchTagModels {apiRoot {key ""}} {
    set req [::auto_comment::tagModelCmd $apiRoot $key]
    set raw ""
    set failed [catch {exec {*}[dict get $req cmd] 2>@1} raw]
    set authfile [dict get $req authfile]
    if {$authfile ne ""} { catch {file delete -force $authfile} }
    if {$failed} { return [list 0 {}] }
    return [::auto_comment::tagAnswer $raw]
}

# ::auto_comment::fetchTagModelsAsync
#   fetchTagModels without blocking the event loop; callback is called as
#   `callback answered models`, the two fields fetchTagModels returns.
proc ::auto_comment::fetchTagModelsAsync {apiRoot key callback} {
    set req [::auto_comment::tagModelCmd $apiRoot $key]
    ::auto_comment::curlAsync [dict get $req cmd] [list \
        ::auto_comment::tagModelsAnswered [dict get $req authfile] $callback]
}

# ::auto_comment::tagModelsAnswered
#   The /api/tags request finished: its auth file goes, and the answer goes to
#   the callback (a failed request is {0 {}}, as in fetchTagModels).
proc ::auto_comment::tagModelsAnswered {authfile callback ok raw} {
    if {$authfile ne ""} { catch { file delete -force $authfile } }
    if {!$ok} {
        {*}$callback 0 {}
        return
    }
    {*}$callback {*}[::auto_comment::tagAnswer $raw]
}

# ::auto_comment::tagModelCmd
#   The curl command for one Ollama-style /api/tags request, with the auth file
#   it reads the key from, as a dict {cmd ... authfile ...}.
proc ::auto_comment::tagModelCmd {apiRoot key} {
    # --fail: a server that answers /api/tags with a 404 (LM Studio, vLLM) must
    # count as "no native list", or its empty body would suppress the generic
    # fallback that exists for exactly those servers.
    set cmd [list curl -s -L --fail --max-time 15 --connect-timeout 4 \
        -H {Accept: application/json}]
    # A keyed request must not be redirected down to cleartext; the hosted base
    # is https by construction, a local one usually is not.
    if {[regexp -nocase {^https://} $apiRoot]} { lappend cmd --proto-redir =https }
    set authfile ""
    if {$key ne ""} {
        if {![catch {set authfile [::auto_comment::writeCurlConfig \
                "Authorization: Bearer $key"]} err]} {
            lappend cmd --config $authfile
        } else {
            ::auto_comment::logDebug "Auto Comment: cannot write the auth file: $err"
        }
    }
    lappend cmd [string trimright $apiRoot /]/tags
    return [dict create cmd $cmd authfile $authfile]
}

# ::auto_comment::tagAnswer
#   Turn a /api/tags body into {answered models}. A 200 is not enough: a server
#   that answers unknown paths with its web UI returns HTML, which parses to no
#   models - and a valid empty models array must not be treated the same way, or
#   an Ollama with no chat model would get the unfiltered generic list. Only a
#   body with a models array is the native list.
proc ::auto_comment::tagAnswer {raw} {
    if {![regexp {"models"\s*:} $raw]} { return [list 0 {}] }
    return [list 1 [::auto_comment::parseOllamaTags $raw]]
}

# ::auto_comment::fetchOllamaModels
#   The hosted model list from ollama.com's /api/tags. It answers without a key,
#   so the list is usable before one is entered, and the key rides the https
#   connection when there is one.
proc ::auto_comment::fetchOllamaModels {} {
    lassign [::auto_comment::fetchTagModels $::auto_comment::ollamaBase \
        $::auto_comment::ollamaKey] answered models
    if {!$answered} { return {} }
    return $models
}

# ::auto_comment::fetchOllamaModelsAsync
#   fetchOllamaModels on the event loop; callback is called with the same list.
proc ::auto_comment::fetchOllamaModelsAsync {callback} {
    ::auto_comment::fetchTagModelsAsync $::auto_comment::ollamaBase \
        $::auto_comment::ollamaKey [list ::auto_comment::ollamaModelsAnswered $callback]
}

# ::auto_comment::ollamaModelsAnswered
#   The hosted /api/tags request finished: a server that did not answer the
#   native list offers nothing, as in fetchOllamaModels.
proc ::auto_comment::ollamaModelsAnswered {callback answered models} {
    if {!$answered} { set models {} }
    {*}$callback $models
}

# ::auto_comment::localModelList
#   The local channel's models and the URLs they were asked for, as a two-element
#   list. The local server is asked for /api/tags first and the same
#   capability filter is applied as on the hosted channel; a server that does not
#   answer that path falls back to the generic /v1/models list, which is
#   reported unfiltered because nothing is known about those models.
#
#   The targets are returned with the models, not recomputed by the caller: the
#   failure warning must name what was actually tried, and a second computation
#   can drift from the first.
proc ::auto_comment::localModelList {} {
    set base [::auto_comment::baseUrl $::auto_comment::localUrl]
    if {$base eq ""} { return [list {} {}] }
    set tagUrl "$base/api/tags"
    lassign [::auto_comment::fetchTagModels "$base/api"] answered models
    if {$answered} { return [list $models [list $tagUrl]] }
    return [list [::auto_comment::fetchUrlModels $base ""] \
                 [::auto_comment::targetUrls $base]]
}

# ::auto_comment::localModelListAsync
#   localModelList without blocking the event loop; callback is called with the
#   same {models targets} list, and targets is what the failure message names.
proc ::auto_comment::localModelListAsync {callback} {
    set base [::auto_comment::baseUrl $::auto_comment::localUrl]
    if {$base eq ""} {
        after 0 [list {*}$callback [list {} {}]]
        return
    }
    set tagUrl "$base/api/tags"
    ::auto_comment::fetchTagModelsAsync "$base/api" "" \
        [list ::auto_comment::localModelsAnswered $callback $base $tagUrl]
}

# ::auto_comment::localModelsAnswered
#   The native list answered or not: a server without /api/tags falls back to
#   the generic list, as in localModelList.
proc ::auto_comment::localModelsAnswered {callback base tagUrl answered models} {
    if {$answered} {
        {*}$callback [list $models [list $tagUrl]]
        return
    }
    ::auto_comment::fetchUrlModelsAsync $base "" \
        [list ::auto_comment::localModelsFallback $callback $base]
}

# ::auto_comment::localModelsFallback
#   The generic list is in: report it with the URLs targetUrls names.
proc ::auto_comment::localModelsFallback {callback base models} {
    {*}$callback [list $models [::auto_comment::targetUrls $base]]
}

# ::auto_comment::modelMissing
#   Which prerequisite for a live model list is absent: "endpoint", "key", or
#   "" when the fetch can be attempted. The dialog skips the fetch and says
#   which one is missing instead of sending a request that cannot work.
proc ::auto_comment::modelMissing {provider} {
    switch -- $provider {
        local  { if {[::auto_comment::baseUrl $::auto_comment::localUrl] eq ""} { return endpoint } }
        openai { if {[::auto_comment::baseUrl $::auto_comment::openaiUrl] eq ""} { return endpoint } }
        ollama   { if {$::auto_comment::ollamaKey eq ""} { return key } }
        opencode { if {$::auto_comment::opencodeKey eq ""} { return key } }
        gemini   { if {$::auto_comment::apiKey eq ""} { return key } }
        deepseek { if {$::auto_comment::deepseekApiKey eq ""} { return key } }
    }
    return ""
}

# ::auto_comment::providerModelLabel
#   The name a model-list failure message calls this provider's source.
proc ::auto_comment::providerModelLabel {provider} {
    switch -- $provider {
        deepseek { return DeepSeek }
        local    { return "the local server" }
        openai   { return "the endpoint" }
        ollama   { return "Ollama Cloud" }
        opencode { return "OpenCode Console" }
        pgs      { return "Phoenix Grove" }
    }
    return Gemini
}

# ::auto_comment::providerModelTargets
#   The URLs this provider's fetch tries, as reported on failure. The local
#   channel also reports the native list alone when that one answered.
proc ::auto_comment::providerModelTargets {provider} {
    switch -- $provider {
        deepseek { return [list "$::auto_comment::deepseekApiBase/models"] }
        local    { return [::auto_comment::targetUrls $::auto_comment::localUrl] }
        openai   { return [::auto_comment::targetUrls $::auto_comment::openaiUrl] }
        ollama   { return [list "$::auto_comment::ollamaBase/tags"] }
        opencode { return [list $::auto_comment::opencodeModelsUrl] }
        pgs      { return [list "$::auto_comment::pgsApiBase/tags"] }
    }
    return [list [::auto_comment::geminiModelsUrl]]
}

# ::auto_comment::providerModels
#   Fetch one provider's model list. Returns a dict:
#     label    the name a failure message calls the source
#     targets  the URLs the fetch tried (for the message)
#     models   the ids, or {} when nothing was retrieved
#     missing  "endpoint" or "key" when the fetch was not attempted
proc ::auto_comment::providerModels {provider} {
    set missing [::auto_comment::modelMissing $provider]
    if {$missing ne ""} {
        return [dict create label $provider targets {} models {} missing $missing]
    }
    set label [::auto_comment::providerModelLabel $provider]
    set targets [::auto_comment::providerModelTargets $provider]
    set models {}
    switch -- $provider {
        deepseek {
            set models [::auto_comment::fetchDeepSeekModels]
        }
        local {
            # The local channel speaks Ollama's native API too, so its list is
            # the native one when the server has it: /v1/models answers with the
            # embedding models as well, and the chat endpoint cannot use them.
            lassign [::auto_comment::localModelList] models targets
        }
        openai {
            set models [::auto_comment::fetchUrlModels $::auto_comment::openaiUrl $::auto_comment::openaiKey]
        }
        ollama {
            # /api/tags is the documented list, and it answers without a key
            set models [::auto_comment::fetchOllamaModels]
        }
        opencode {
            set models [::auto_comment::chatCompletionsOnly \
                [::auto_comment::fetchUrlModels "" $::auto_comment::opencodeKey \
                    $::auto_comment::opencodeModelsUrl]]
        }
        pgs {
            lassign [::auto_comment::fetchTagModels $::auto_comment::pgsApiBase \
                $::auto_comment::pgsKey] answered models
            if {!$answered} {
                set models {}
            } else {
                set models [::auto_comment::stripLatestTag $models]
            }
        }
        default {
            set models [::auto_comment::fetchGeminiModels]
        }
    }
    return [dict create label $label targets $targets models $models missing ""]
}

# ::auto_comment::providerModelsAsync
#   providerModels without blocking the event loop. callback is called with the
#   same dict, from the event loop; a provider whose endpoint or key is missing
#   fetches nothing and reports `missing` the same way.
proc ::auto_comment::providerModelsAsync {provider callback} {
    set missing [::auto_comment::modelMissing $provider]
    if {$missing ne ""} {
        after 0 [list {*}$callback [dict create label $provider targets {} \
            models {} missing $missing]]
        return
    }
    set label [::auto_comment::providerModelLabel $provider]
    set targets [::auto_comment::providerModelTargets $provider]
    set done [list ::auto_comment::providerModelsDone $callback $label $targets]
    switch -- $provider {
        deepseek {
            ::auto_comment::fetchDeepSeekModelsAsync $done
        }
        local {
            # The local channel speaks Ollama's native API too, so its list is
            # the native one when the server has it: /v1/models answers with the
            # embedding models as well, and the chat endpoint cannot use them.
            ::auto_comment::localModelListAsync [list \
                ::auto_comment::localProviderDone $callback $label]
        }
        openai {
            ::auto_comment::fetchUrlModelsAsync $::auto_comment::openaiUrl \
                $::auto_comment::openaiKey $done
        }
        ollama {
            # /api/tags is the documented list, and it answers without a key
            ::auto_comment::fetchOllamaModelsAsync $done
        }
        opencode {
            ::auto_comment::fetchUrlModelsAsync "" $::auto_comment::opencodeKey \
                [list ::auto_comment::opencodeModelsDone $callback $label $targets] \
                $::auto_comment::opencodeModelsUrl
        }
        pgs {
            ::auto_comment::fetchTagModelsAsync $::auto_comment::pgsApiBase \
                $::auto_comment::pgsKey \
                [list ::auto_comment::pgsModelsAnswered $callback $label $targets]
        }
        default {
            ::auto_comment::fetchGeminiModelsAsync $done
        }
    }
    return
}

# ::auto_comment::providerModelsDone
#   The async fetchers' answer, assembled into the providerModels dict.
proc ::auto_comment::providerModelsDone {callback label targets models} {
    {*}$callback [dict create label $label targets $targets models $models missing ""]
}

# ::auto_comment::opencodeModelsDone
#   OpenCode's list keeps only the models its chat completions endpoint serves.
proc ::auto_comment::opencodeModelsDone {callback label targets models} {
    ::auto_comment::providerModelsDone $callback $label $targets \
        [::auto_comment::chatCompletionsOnly $models]
}

# ::auto_comment::stripLatestTag
#   Phoenix Grove's Ollama-compatible /api/tags names every model with a
#   ":latest" tag; the chat API takes the bare id, so the picker offers it bare.
proc ::auto_comment::stripLatestTag {models} {
    set out {}
    foreach m $models {
        regsub {^(.+):latest$} $m {\1} m
        lappend out $m
    }
    return [lsort -unique $out]
}

# ::auto_comment::pgsModelsAnswered
#   Phoenix Grove's /api/tags answer: chat models only, bare ids.
proc ::auto_comment::pgsModelsAnswered {callback label targets answered models} {
    if {!$answered} {
        set models {}
    } else {
        set models [::auto_comment::stripLatestTag $models]
    }
    ::auto_comment::providerModelsDone $callback $label $targets $models
}

# ::auto_comment::localProviderDone
#   The local channel's async list arrives as {models targets}.
proc ::auto_comment::localProviderDone {callback label modelList} {
    lassign $modelList models targets
    ::auto_comment::providerModelsDone $callback $label $targets $models
}

# ::auto_comment::modelsCacheKey
#   The key a dialog session caches one endpoint's model list under: one GET
#   per endpoint and key while the dialog is open, so switching providers back
#   and forth does not refetch.
proc ::auto_comment::modelsCacheKey {provider} {
    switch -- $provider {
        local    { return [list local $::auto_comment::localUrl] }
        ollama   { return [list ollama $::auto_comment::ollamaKey] }
        openai   { return [list openai $::auto_comment::openaiUrl $::auto_comment::openaiKey] }
        opencode { return [list opencode $::auto_comment::opencodeKey] }
        pgs      { return [list pgs $::auto_comment::pgsKey] }
        gemini   { return [list gemini $::auto_comment::apiKey] }
        deepseek { return [list deepseek $::auto_comment::deepseekApiKey] }
    }
    return [list $provider]
}

# ::auto_comment::modelStatusWidget
#   The inline line under a model combobox that says "Loading models...", why a
#   fetch did not happen, or why it failed. The combo is $dialog.content.<p>.model.
proc ::auto_comment::modelStatusWidget {combo} {
    if {[string match "*.model" $combo]} {
        return "[string range $combo 0 end-6].models"
    }
    return "$combo.status"
}

# ::auto_comment::setModelStatus
#   Put text on the inline line under a model combobox, when that label exists.
#   A harness's fake widget paths have no such command, so the configure is
#   guarded.
proc ::auto_comment::setModelStatus {combo text} {
    set status [::auto_comment::modelStatusWidget $combo]
    catch { $status configure -text $text }
    return
}

# ::auto_comment::missingModelText
#   Why a model-list fetch did not run, in one line, or "" when it did.
proc ::auto_comment::missingModelText {missing} {
    if {$missing eq "key"} {
        return [::auto_comment::t CoachModelsNeedKey "Enter an API key first to load the model list."]
    }
    if {$missing eq "endpoint"} {
        return [::auto_comment::t CoachModelsNeedEndpoint "Enter an endpoint first to load the model list."]
    }
    return ""
}

# ::auto_comment::applyModelList
#   Fill a model combobox from a providerModels result and set the inline line:
#   cleared on success, one line saying why on failure. The user's typed model
#   is never cleared; an empty model field takes the first id offered.
proc ::auto_comment::applyModelList {combo result} {
    set models [dict get $result models]
    set missing [dict get $result missing]
    if {$missing ne ""} {
        ::auto_comment::setModelStatus $combo [::auto_comment::missingModelText $missing]
        return 0
    }
    if {[llength $models] > 0} {
        catch { $combo configure -values $models }
        if {[catch {set var [$combo cget -textvariable]}] == 0 && $var ne ""} {
            if {![info exists $var] || [set $var] eq ""} {
                set $var [lindex $models 0]
            }
        }
        ::auto_comment::setModelStatus $combo ""
        return 1
    }
    set label [dict get $result label]
    set msg [::auto_comment::t CoachModelsFailed "Could not load the model list from"]
    append msg " $label"
    set targets [dict get $result targets]
    if {[llength $targets] > 0} { append msg " (tried: [join $targets {, }])" }
    append msg "."
    ::auto_comment::setModelStatus $combo $msg
    return 0
}

# ::auto_comment::loadModels
#   Fetch and apply a provider's model list synchronously, for a caller that can
#   wait; the settings dialog uses the asynchronous path (autoLoadModels,
#   providerModelsAsync) so its Tk loop stays live. On failure the result is
#   reported on the inline line under the model field, never in a modal box,
#   and whatever the user typed stays in the field.
proc ::auto_comment::loadModels {combo provider} {
    return [::auto_comment::applyModelList $combo [::auto_comment::providerModels $provider]]
}

# ::auto_comment::autoLoadModels
#   The dialog's model-list hook: called on open and whenever the provider or
#   endpoint changes. It shows "Loading models..." (or which prerequisite is
#   missing), then fetches once per endpoint per dialog session and caches the
#   answer so switching providers back and forth does not refetch. The fetch
#   runs on the event loop, so the dialog stays live while a slow or dead
#   endpoint is asked.
proc ::auto_comment::autoLoadModels {w provider} {
    variable modelCache
    variable modelInflight
    variable modelSeq
    variable modelSession
    if {![info exists modelCache]} { set modelCache [dict create] }
    if {![info exists modelInflight]} { set modelInflight [dict create] }
    if {![info exists modelSeq]} { set modelSeq 0 }
    if {![info exists modelSession]} { set modelSession 0 }
    set section $w.content.$provider
    if {![winfo exists $section]} { return }
    set combo $section.model
    set missing [::auto_comment::modelMissing $provider]
    if {$missing ne ""} {
        ::auto_comment::setModelStatus $combo [::auto_comment::missingModelText $missing]
        return
    }
    set ck [::auto_comment::modelsCacheKey $provider]
    if {[dict exists $modelCache $ck]} {
        ::auto_comment::fillModels $w $provider [dict get $modelCache $ck]
        return
    }
    if {[dict exists $modelInflight $ck]} { return }
    incr modelSeq
    # The marker carries this fetch's number: a later session or selection
    # starts its own fetch under a new number, and the older answer must not
    # clear or fill for it.
    dict set modelInflight $ck $modelSeq
    ::auto_comment::setModelStatus $combo [::auto_comment::t CoachModelsLoading "Loading models..."]
    # Let the line paint, and the dialog's own handlers run, before the request
    # starts.
    after 40 [list ::auto_comment::autoLoadRun $w $provider $ck $modelSeq $modelSession]
    return
}

# ::auto_comment::autoLoadRun
#   The deferred half of autoLoadModels: start the fetch, unless the dialog
#   session, the dialog, its section or the endpoint it was asked for is gone
#   by the time the timer fires. The in-flight marker stays until the answer
#   arrives.
proc ::auto_comment::autoLoadRun {w provider ck seq session} {
    variable modelInflight
    variable modelSession
    if {![info exists modelSession] || $modelSession ne $session} { return }
    if {![info exists modelInflight] || ![dict exists $modelInflight $ck]} { return }
    if {[dict get $modelInflight $ck] ne $seq} { return }
    set live [expr {[winfo exists $w] && [winfo exists $w.content.$provider] \
        && [::auto_comment::modelsCacheKey $provider] eq $ck}]
    if {!$live} {
        dict unset modelInflight $ck
        return
    }
    ::auto_comment::providerModelsAsync $provider \
        [list ::auto_comment::autoLoadDone $w $provider $ck $seq $session]
    return
}

# ::auto_comment::autoLoadDone
#   The fetch finished: cache the answer under the key it was asked for, and
#   fill the combo only if the dialog session, that section and that endpoint
#   are still the ones on screen. An answer for a closed dialog or a superseded
#   fetch is dropped.
proc ::auto_comment::autoLoadDone {w provider ck seq session result} {
    variable modelCache
    variable modelInflight
    variable modelSession
    if {![info exists modelSession] || $modelSession ne $session} { return }
    if {![info exists modelCache]} { set modelCache [dict create] }
    if {[info exists modelInflight] && [dict exists $modelInflight $ck]} {
        if {[dict get $modelInflight $ck] ne $seq} { return }
        dict unset modelInflight $ck
    }
    dict set modelCache $ck $result
    if {![winfo exists $w] || ![winfo exists $w.content.$provider]} { return }
    if {[::auto_comment::modelsCacheKey $provider] ne $ck} { return }
    ::auto_comment::fillModels $w $provider $result
    return
}

# ::auto_comment::fillModels w provider result
#   Apply a model list to the dialog's model field and rebuild the effort control
#   when the list filled an empty field with its first model: the thinking levels
#   and hints follow the model, so leaving the old model's control in place showed
#   choices the newly selected model does not accept.
proc ::auto_comment::fillModels {w provider result} {
    set combo $w.content.$provider.model
    if {![winfo exists $combo]} {
        return [::auto_comment::applyModelList $combo $result]
    }
    set var ""
    catch { set var [$combo cget -textvariable] }
    set before ""
    if {$var ne "" && [info exists $var]} { set before [set $var] }
    set ok [::auto_comment::applyModelList $combo $result]
    set after $before
    if {$var ne "" && [info exists $var]} { set after [set $var] }
    if {$ok && $before ne $after} {
        catch { ::auto_comment::modelChanged $w }
    }
    return $ok
}

# Native Gemini and DeepSeek request specs and reply parsers, for the
# asynchronous entry point. The blocking procs below keep their own transports,
# debug logging included; these carry only what a second entry point needs, so
# the async path cannot fall back to exec on the Tk thread for either provider.
#
# Both stream: the reply is the curl child's stdout and the header block (the
# status) is dumped to a file, so the answer is read while it arrives - the
# shape the generic chat spec takes with `stream` set.
proc ::auto_comment::geminiSpec {prompt {timeout ""} {idle ""} {messages ""}} {
    if {$timeout eq ""} { set timeout [::auto_comment::requestCeilingValue] }
    if {$idle eq ""} { set idle [::auto_comment::idleTimeoutSeconds] }
    set model $::auto_comment::model
    set url "$::auto_comment::geminiApiBase/$model:streamGenerateContent?alt=sse"
    set body [::auto_comment::geminiBody $prompt $messages]
    if {[catch {set tmpfile [::auto_comment::writeRequestFile $body req]} err]} {
        return [dict create error "ERROR: cannot write the request: $err"]
    }
    if {[catch {set headfile [::auto_comment::writeRequestFile "" head]} err]} {
        catch {file delete -force $tmpfile}
        return [dict create error "ERROR: cannot write the request: $err"]
    }
    # The key file is for the curl fallback only, as in chatSpec and
    # deepseekSpec: the native transport sends the header from memory, and the
    # key need not sit on disk for the length of the request.
    set authfile ""
    if {[llength [info commands sc_httpPost]] == 0 && $::auto_comment::apiKey ne ""} {
        if {[::auto_comment::cleartextKeyError $url $::auto_comment::apiKey] eq ""} {
            if {[catch {set authfile [::auto_comment::writeCurlConfig \
                    "x-goog-api-key: $::auto_comment::apiKey"]} err]} {
                catch {file delete -force $tmpfile}
                catch {file delete -force $headfile}
                return [dict create error "ERROR: cannot write the request: $err"]
            }
        }
    }
    set args [list curl -s -N --connect-timeout 15 {*}[::auto_comment::timeoutArgs $timeout $idle] \
        -H {Content-Type: application/json}]
    if {$authfile ne ""} { lappend args --config $authfile }
    lappend args -D $headfile -X POST -d @$tmpfile $url
    set headers [list "Content-Type: application/json" \
        "x-goog-api-key: $::auto_comment::apiKey"]
    return [dict create args $args tmpfile $tmpfile headfile $headfile authfile $authfile \
        url $url headers $headers body $body timeout $timeout idle $idle]
}

proc ::auto_comment::deepseekSpec {prompt {timeout ""} {idle ""} {messages ""} {effortOverride ""}} {
    if {$timeout eq ""} { set timeout [::auto_comment::requestCeilingValue] }
    if {$idle eq ""} { set idle [::auto_comment::idleTimeoutSeconds] }
    set model $::auto_comment::deepseekModel
    set url "$::auto_comment::deepseekApiBase/chat/completions"
    set body [::auto_comment::deepseekBody $prompt $messages $effortOverride]
    if {[catch {set tmpfile [::auto_comment::writeRequestFile $body req]} err]} {
        return [dict create error "ERROR: cannot write the request: $err"]
    }
    # The key file is for the curl fallback only, as in chatSpec: the native
    # transport sends the header from memory, and the key need not sit on disk
    # for the length of the request.
    set authfile ""
    if {[llength [info commands sc_httpPost]] == 0 && [catch {set authfile [::auto_comment::writeCurlConfig \
            "Authorization: Bearer $::auto_comment::deepseekApiKey"]} err]} {
        catch {file delete -force $tmpfile}
        return [dict create error "ERROR: cannot write the request: $err"]
    }
    if {[catch {set headfile [::auto_comment::writeRequestFile "" head]} err]} {
        catch {file delete -force $tmpfile}
        catch {file delete -force $authfile}
        return [dict create error "ERROR: cannot write the request: $err"]
    }
    set args [list curl -s -N --connect-timeout 15 {*}[::auto_comment::timeoutArgs $timeout $idle] \
        -H {Content-Type: application/json} --config $authfile \
        -D $headfile -X POST --data-binary @$tmpfile $url]
    set headers [list "Content-Type: application/json" \
        "Authorization: Bearer $::auto_comment::deepseekApiKey"]
    return [dict create args $args tmpfile $tmpfile headfile $headfile authfile $authfile \
        url $url headers $headers body $body timeout $timeout idle $idle]
}

# ::auto_comment::geminiEffortLevels
#   The thinking levels a Gemini 3 model accepts. The Pro and Flash families
#   differ; a 3.x name that names neither gets the conservative pair.
proc ::auto_comment::geminiEffortLevels {model} {
    set m [string trim $model]
    if {[regexp -nocase {^gemini-3.*pro} $m]} { return {LOW HIGH} }
    if {[regexp -nocase {^gemini-3.*flash} $m]} { return {MINIMAL LOW MEDIUM HIGH} }
    return {LOW HIGH}
}

# ::auto_comment::geminiEffortMode
#   Which thinking control a Gemini model takes: "level" for the Gemini 3
#   family (thinkingLevel), "budget" for Gemini 2.5 (thinkingBudget), "" for a
#   model with no thinking control. The two controls are never sent together.
proc ::auto_comment::geminiEffortMode {model} {
    set m [string trim $model]
    if {[regexp -nocase {^gemini-3([.-]|$)} $m]} { return level }
    if {[regexp -nocase {^gemini-2\.5([.-]|$)} $m]} { return budget }
    return ""
}

# ::auto_comment::geminiBody
#   The Gemini request body. includeThoughts is set whenever the model takes a
#   thinking control: the thought parts then stream out as bytes, which is what
#   lets the idle timer tell a model that is thinking from a stalled
#   connection. The parser discards the thought text.
proc ::auto_comment::geminiBody {prompt {messages ""}} {
    set esc [::auto_comment::escapeJson $prompt]
    variable reasoningEffort
    set mode [::auto_comment::geminiEffortMode $::auto_comment::model]
    set gen ""
    if {$mode ne ""} {
        set field "\"includeThoughts\":true"
        set v [string trim $reasoningEffort]
        if {![::auto_comment::effortIsDefault $v]} {
            switch -- $mode {
                level {
                    set lvl [string toupper $v]
                    if {$lvl in [::auto_comment::geminiEffortLevels $::auto_comment::model]} {
                        append field ",\"thinkingLevel\":\"$lvl\""
                    }
                }
                budget {
                    if {[string is integer -strict $v] && $v >= 0} {
                        append field ",\"thinkingBudget\":$v"
                    }
                }
            }
        }
        set gen ",\"generationConfig\":{\"thinkingConfig\":{$field}}"
    }
    if {[llength $messages]} {
        set contents [::auto_comment::geminiContentsJson $messages]
    } else {
        set contents "\[{\"parts\":\[{\"text\":\"$esc\"}\]}\]"
    }
    return "{\"contents\":$contents$gen}"
}

# ::auto_comment::deepseekBody
#   The DeepSeek request body: streamed, with reasoning_effort only when the
#   effort is not the model's default.
proc ::auto_comment::deepseekBody {prompt {messages ""} {effortOverride ""}} {
    set model [::auto_comment::escapeJson $::auto_comment::deepseekModel]
    set esc [::auto_comment::escapeJson $prompt]
    if {[llength $messages]} {
        set msgs [::auto_comment::messagesJson $messages]
    } else {
        set msgs "\[{\"role\":\"user\",\"content\":\"$esc\"}\]"
    }
    variable reasoningEffort
    set effort ""
    set v ""
    if {$effortOverride ne ""} {
        set v [string trim $effortOverride]
    } elseif {![::auto_comment::effortIsDefault $reasoningEffort]} {
        set v [string trim $reasoningEffort]
    }
    if {$v ne "" && $v in {none low high max}} {
        append effort ",\"reasoning_effort\":\"[::auto_comment::escapeJson $v]\""
    }
    return "{\"model\":\"$model\",\"messages\":$msgs,\"stream\":true,\"temperature\":1.0$effort}"
}

proc ::auto_comment::geminiText {raw} {
    if {[regexp {"error"\s*:\s*\{?} $raw]} {
        set errMsg ""
        regexp {"message"\s*:\s*"([^"]*)"} $raw -> errMsg
        if {$errMsg eq ""} {
            set errMsg [::auto_comment::replyError $raw]
        }
        return "ERROR: $errMsg"
    }
    if {[::auto_comment::streamKind $raw] eq "sse"} {
        if {![::auto_comment::streamComplete $raw]} {
            return "ERROR: request failed: the reply stream ended before it finished"
        }
        set text [::auto_comment::geminiStreamText $raw]
    } elseif {[regexp {"text"\s*:\s*"((?:[^"\\]|\\.)*)"} $raw -> rawText]} {
        set text [::auto_comment::unescapeJson $rawText]
    } else {
        return "ERROR: Could not parse the Gemini response (it may have been blocked by safety filters)."
    }
    set text [::auto_comment::cleanupText $text]
    if {$text eq ""} {
        return "ERROR: Gemini returned an empty response (it may have been blocked by safety filters)."
    }
    return $text
}

proc ::auto_comment::deepseekText {raw} {
    if {[regexp {"error"\s*:\s*\{?} $raw]} {
        set errMsg ""
        regexp {"message"\s*:\s*"([^"]*)"} $raw -> errMsg
        if {$errMsg eq ""} {
            set errMsg [::auto_comment::replyError $raw]
        }
        return "ERROR: $errMsg"
    }
    if {[::auto_comment::streamKind $raw] eq "sse"} {
        if {![::auto_comment::streamComplete $raw]} {
            return "ERROR: request failed: the reply stream ended before it finished"
        }
        set text [::auto_comment::openaiStreamText $raw]
    } elseif {[regexp {"content"\s*:\s*"((?:[^"\\]|\\.)*)"} $raw -> rawText]} {
        set text [::auto_comment::unescapeJson $rawText]
    } else {
        return "ERROR: Could not parse the DeepSeek response."
    }
    set text [::auto_comment::cleanupText $text]
    if {$text eq ""} {
        return "ERROR: DeepSeek returned an empty response."
    }
    return $text
}

# ::auto_comment::queryGemini
#   Sends the prompt to the Gemini API.
#   Returns the generated commentary text, or "" on failure.
#
proc ::auto_comment::queryGemini {prompt} {
    set model $::auto_comment::model
    set url "$::auto_comment::geminiApiBase/$model:streamGenerateContent?alt=sse"

    # DEBUG: Log the prompt being sent
    ::auto_comment::logDebug "\n===== GEMINI API REQUEST ====="
    ::auto_comment::logDebug "Model: $model"
    ::auto_comment::logDebug "Prompt:"
    ::auto_comment::logDebug $prompt
    ::auto_comment::logDebug "===============================\n"

    set jsonBody [::auto_comment::geminiBody $prompt]

    set tmpfile [::auto_comment::writeRequestFile $jsonBody req]

    set result ""
    set ok 0

    if {![catch {exec curl -s --connect-timeout 15 \
            {*}[::auto_comment::timeoutArgs [::auto_comment::requestCeilingValue] [::auto_comment::idleTimeoutSeconds]] \
            -H "Content-Type: application/json" \
            -H "x-goog-api-key: $::auto_comment::apiKey" \
            -X POST \
            -d @$tmpfile \
            $url 2>@1} result]} {
        set ok 1
    } else {
        ::auto_comment::logDebug "Auto Comment: curl error: $result"
    }

    catch {file delete -force $tmpfile}

    if {!$ok} {
        set result [::auto_comment::curlTimeoutReason [string trim $result] [::auto_comment::idleTimeoutSeconds]]
        return "ERROR: Gemini request failed (network error or timeout): [string range $result 0 300]"
    }

    # DEBUG: Log the raw response
    ::auto_comment::logDebug "\n===== GEMINI API RESPONSE ====="
    ::auto_comment::logDebug $result
    ::auto_comment::logDebug "===============================\n"

    set text [::auto_comment::geminiText $result]
    if {[string match "ERROR:*" $text]} { return $text }
    return [::auto_comment::cleanupText $text]
}

# ::auto_comment::queryDeepSeek
#   Sends the prompt to the DeepSeek API (OpenAI-compatible).
#   Returns the generated commentary text, or "" on failure.
#
proc ::auto_comment::queryDeepSeek {prompt} {
    set model $::auto_comment::deepseekModel
    set url "$::auto_comment::deepseekApiBase/chat/completions"

    # DEBUG: Log the prompt being sent
    ::auto_comment::logDebug "\n===== DEEPSEEK API REQUEST ====="
    ::auto_comment::logDebug "Model: $model"
    ::auto_comment::logDebug "Prompt:"
    ::auto_comment::logDebug $prompt
    ::auto_comment::logDebug "================================\n"

    set jsonBody [::auto_comment::deepseekBody $prompt]

    set tmpfile [::auto_comment::writeRequestFile $jsonBody req]
    set authfile ""
    if {[catch {set authfile [::auto_comment::writeCurlConfig \
            "Authorization: Bearer $::auto_comment::deepseekApiKey"]} err]} {
        catch {file delete -force $tmpfile}
        return "ERROR: cannot write the request: $err"
    }

    set result ""
    set ok 0

    if {![catch {exec curl -s --connect-timeout 15 \
            {*}[::auto_comment::timeoutArgs [::auto_comment::requestCeilingValue] [::auto_comment::idleTimeoutSeconds]] \
            -H "Content-Type: application/json" \
            --config $authfile \
            -X POST \
            --data-binary @$tmpfile \
            $url 2>@1} result]} {
        set ok 1
    } else {
        ::auto_comment::logDebug "Auto Comment: curl error: $result"
    }

    catch {file delete -force $tmpfile}
    catch {file delete -force $authfile}

    if {!$ok} {
        set result [::auto_comment::curlTimeoutReason [string trim $result] [::auto_comment::idleTimeoutSeconds]]
        return "ERROR: DeepSeek request failed (network error or timeout): [string range $result 0 300]"
    }

    # DEBUG: Log the raw response
    ::auto_comment::logDebug "\n===== DEEPSEEK API RESPONSE ====="
    ::auto_comment::logDebug $result
    ::auto_comment::logDebug "=================================\n"

    set text [::auto_comment::deepseekText $result]
    if {[string match "ERROR:*" $text]} { return $text }
    return [::auto_comment::cleanupText $text]
}

# ::auto_comment::getOpeningName
#   Retrieves the full opening name for a given ECO code.
#
proc ::auto_comment::getOpeningName {eco} {
    if {$eco eq ""} { return "" }
    
    # sc_eco summary $eco 0 returns lines from scid.eco:
    # "A00 [Barnes Opening]  1. f3"
    # Note: the second argument 0 disables translation for consistent parsing.
    set summary [sc_eco summary $eco 0]
    if {$summary ne ""} {
        set lines [split $summary "\n"]
        foreach line $lines {
            if {[regexp {^([A-E]\d\d[a-z]?\d?)\s+\[([^\]]+)\]} $line -> code description]} {
                # Return the matched code and description
                # return "$code $description"
                return "$description"
            }
        }
    }
    return $eco
}

# ::auto_comment::getTempDir
#   Returns a suitable temporary directory.
#
proc ::auto_comment::getTempDir {} {
    if {[info exists ::env(TMPDIR)]} {
        return $::env(TMPDIR)
    } elseif {[info exists ::env(TEMP)]} {
        return $::env(TEMP)
    } elseif {[info exists ::env(TMP)]} {
        return $::env(TMP)
    } elseif {[file isdirectory "/tmp"]} {
        return "/tmp"
    } else {
        return [pwd]
    }
}
