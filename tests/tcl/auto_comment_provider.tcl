# Copyright (C) 2025-2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# auto_comment_provider.tcl -- Tk-free tests for the provider layer of
# tcl/tools/auto_comment.tcl.
#
#   tclsh tests/tcl/auto_comment_provider.tcl
#
# The transport, the URL joins, the auth decision and the reply/error parsing
# are pure functions once Tk is stubbed, so they can be checked without a
# display, a network or a model. Everything the dialogs add on top of them
# (packing, section switching, persistence) still needs one manual run.

set fails 0
set checks 0

proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        if {$detail eq ""} {
            puts "  FAIL $label"
        } else {
            puts "  FAIL $label -- $detail"
        }
    }
}

proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

# --------------------------------------------------------------- environment --
# Stubs for the parts of scid that auto_comment.tcl touches at load time.
proc options.store {varname {default ""}} {
    if {![info exists $varname]} { set $varname $default }
}
namespace eval ttk {}
namespace eval ::auto_comment {}
proc winfo {args} { return 0 }
set ::boxes {}
proc tk_messageBox {args} { lappend ::boxes $args ; return ok }
proc raise {w} { set ::raisedWindow $w }
proc focus {args} { set ::focusedWindow $args }
proc ttk::label {args} {}
proc ttk::labelframe {args} {}
proc ttk::entry {args} {}
proc ttk::button {args} {}
proc ttk::combobox {args} {}
proc ttk::frame {args} {}
proc ttk::checkbutton {args} {}
proc pack {args} {}
proc bind {args} {}
proc font {{args ""}} { return "" }
proc openURL {args} {}
set ::language E
set ::translatePieces 0

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl tools auto_comment.tcl]

# A temp directory of our own, so the request-file test never writes into the
# shared one. It lives in the OS temp directory, not in the source tree, so an
# aborted run cannot leave junk behind in the repository.
set sysTmp [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) \
              : [info exists ::env(TEMP)] ? $::env(TEMP) : "/tmp"}]
set tmproot [file join $sysTmp "auto_comment_test_[pid]"]
catch {file delete -force $tmproot}
file mkdir $tmproot
set ::env(TMPDIR) $tmproot

# ------------------------------------------------------------- provider list --
puts "\n== provider list =="
checkEq "all eight providers" [::auto_comment::providerList] {none local ollama openai opencode pgs gemini deepseek}
check "none first so a fresh install sends nothing" \
    [expr {[lindex [::auto_comment::providerList] 0] eq "none"}]

# ---------------------------------------------------------- provider labels --
# The combo shows a label and the options file keeps the id. The two Ollama
# channels are why: "local" and "ollama" are the same product name to anyone
# who does not already know that one is a server on this machine and the other
# is a hosted service.
puts "\n== provider labels =="
checkEq "one label per provider" [llength [::auto_comment::providerLabels]] 8
checkEq "the labels are all different" \
    [llength [lsort -unique [::auto_comment::providerLabels]]] 8
checkEq "Phoenix Grove has its own label" [::auto_comment::providerLabel pgs] {Phoenix Grove}
checkEq "the local channel says so" [::auto_comment::providerLabel local] {Ollama - local server}
checkEq "the hosted channel says so" [::auto_comment::providerLabel ollama] {Ollama Cloud (hosted)}
foreach id [::auto_comment::providerList] {
    checkEq "$id round-trips through its label" \
        [::auto_comment::providerFromLabel [::auto_comment::providerLabel $id]] $id
}
checkEq "a bare product name is not a provider" [::auto_comment::providerFromLabel Ollama] {}
checkEq "an empty label is not a provider" [::auto_comment::providerFromLabel ""] {}
# Picking a label stores the id, and only a label we wrote is accepted.
set ::auto_comment::provider none
checkEq "picking the local label stores local" \
    [::auto_comment::pickProvider {Ollama - local server}] local
checkEq "... and the variable holds the id" $::auto_comment::provider local
checkEq "picking the cloud label stores ollama" \
    [::auto_comment::pickProvider {Ollama Cloud (hosted)}] ollama
checkEq "... and the variable holds that id" $::auto_comment::provider ollama
set ::auto_comment::provider none
checkEq "an unknown label picks nothing" [::auto_comment::pickProvider {Some other model}] {}
checkEq "... and leaves the provider alone" $::auto_comment::provider none

# ----------------------------------------------------------------- readiness --
puts "\n== readiness =="
set ::auto_comment::provider none
checkEq "none is a refusal, not a failure" [::auto_comment::providerReady] {no model selected}

set ::auto_comment::provider ollama
set ::auto_comment::ollamaKey ""
set ::auto_comment::ollamaModel "deepseek-v4.1-flash:1017"
checkEq "ollama cloud needs its key" [::auto_comment::providerReady] {no Ollama Cloud key set}
set ::auto_comment::ollamaKey "k"
set ::auto_comment::ollamaModel ""
checkEq "ollama cloud needs its model" [::auto_comment::providerReady] {no Ollama model selected}
set ::auto_comment::ollamaModel "deepseek-v4.1-flash:1017"
checkEq "ollama cloud ready" [::auto_comment::providerReady] {}

set ::auto_comment::ollamaKey ""
checkEq "a keyless ollama request is refused before anything is sent" \
    [::auto_comment::query "hi" 50] "ERROR: no Ollama Cloud key set"
set ::auto_comment::ollamaKey "k"

set ::auto_comment::provider opencode
set ::auto_comment::opencodeKey ""
set ::auto_comment::opencodeModel "glm-5.3-flash"
checkEq "opencode needs its key" [::auto_comment::providerReady] {no OpenCode key set}
set ::auto_comment::opencodeKey "k"
set ::auto_comment::opencodeModel ""
checkEq "opencode needs its model" [::auto_comment::providerReady] {no OpenCode model selected}
set ::auto_comment::opencodeModel "glm-5.3-flash"
checkEq "opencode ready" [::auto_comment::providerReady] {}

set ::auto_comment::provider pgs
set ::auto_comment::pgsKey ""
set ::auto_comment::pgsModel "glm-5.3"
checkEq "Phoenix Grove needs its key" [::auto_comment::providerReady] {no Phoenix Grove key set}
set ::auto_comment::pgsKey "k"
set ::auto_comment::pgsModel ""
checkEq "Phoenix Grove needs its model" [::auto_comment::providerReady] {no Phoenix Grove model selected}
set ::auto_comment::pgsModel "glm-5.3"
checkEq "Phoenix Grove ready" [::auto_comment::providerReady] {}

set ::auto_comment::provider local
set ::auto_comment::localUrl "http://localhost:11434"
set ::auto_comment::localModel ""
checkEq "local needs a model" [::auto_comment::providerReady] {no local model selected}
set ::auto_comment::localModel "qwen3:8b"
checkEq "local ready and needs no key" [::auto_comment::providerReady] {}

set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.deepseek.com"
set ::auto_comment::openaiModel ""
checkEq "openai needs a model" [::auto_comment::providerReady] {no model selected}
set ::auto_comment::openaiModel "deepseek-v4-pro"
checkEq "openai ready without a key" [::auto_comment::providerReady] {}

set ::auto_comment::provider bogus
checkEq "unknown provider is named" [::auto_comment::providerReady] "unknown provider: bogus"

# The key reaches disk only for the curl run that needs a config file. When the
# native transport is in the build the header is sent from memory, and the spec is
# built without the file - the comment above ::auto_comment::postNative says so, and
# it was not true while chatSpec wrote it unconditionally.
set ::auto_comment::provider ollama
set ::auto_comment::ollamaKey "k"
set ::auto_comment::ollamaModel "deepseek-v4.1-flash:1017"
proc sc_httpPost {args} { return "" }
set nativeSpec [::auto_comment::chatSpec "hi" 50]
checkEq "a native request writes no key file" [dict get $nativeSpec authfile] ""
rename sc_httpPost ""
set curlSpec [::auto_comment::chatSpec "hi" 50]
check "a curl request does write one" \
    [expr {[dict get $curlSpec authfile] ne ""}] [dict get $curlSpec authfile]
# The blocking path always runs curl, whatever the build has, so it asks for the
# file explicitly: gating on the build left it without a key and the endpoint
# answered 401.
proc sc_httpPost {args} { return "" }
set blockingSpec [::auto_comment::chatSpec "hi" 50 180 1]
rename sc_httpPost ""
check "a blocking curl request writes one in a build with the native command" \
    [expr {[dict get $blockingSpec authfile] ne ""}] [dict get $blockingSpec authfile]
foreach f {authfile tmpfile replyfile errfile} {
    catch { file delete -force [dict get $blockingSpec $f] }
}
foreach spec [list $curlSpec $nativeSpec] {
    foreach f {authfile tmpfile replyfile errfile} {
        catch { if {[dict get $spec $f] ne ""} { file delete -force [dict get $spec $f] } }
    }
}

# A native request that failed with no reason - WinHTTP gives none for a failed
# send or receive - is a failed request, not a reply for the provider's parser to
# misread as one it could not parse.
set ::nativeAnswer ""
set ::auto_comment::async(probe0) [dict create spec [dict create headers {} \
    replyfile "" errfile "" tmpfile "" authfile ""] \
    callback {set ::nativeAnswer} parser {apply {{raw} {return "PARSED:$raw"}}} native 1 \
    progress "" shown "" shownAt 0 scanned 0 out "" \
    cont [dict create prompt "" maxTokens 0 ceiling 0 idle 0 answer "" think "" \
        stage initial started 0 rawAccum 0]]
::auto_comment::nativeReply probe0 0 ""
check "a status-0 answer with no reason is reported as a failed request" \
    [string match "ERROR: request failed:*" $::nativeAnswer] $::nativeAnswer

set ::auto_comment::provider none
checkEq "no provider means no model label" [::auto_comment::activeModelLabel] ""
set ::auto_comment::provider ollama
set ::auto_comment::ollamaKey "k"
set ::auto_comment::ollamaModel "deepseek-v4.1-flash:1017"
# The record names the model alone: which provider reached it is an
# implementation detail, and the Annotator tag reads like a person wrote it.
checkEq "the label names the model, not the provider" \
    [::auto_comment::activeModelLabel] {deepseek-v4.1-flash:1017}
set ::auto_comment::provider local
set ::auto_comment::localModel "qwen3:8b"
checkEq "a local model is named the same way" \
    [::auto_comment::activeModelLabel] {qwen3:8b}
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.deepseek.com"
set ::auto_comment::openaiModel "deepseek-v4-pro"
checkEq "and an OpenAI-compatible one too" \
    [::auto_comment::activeModelLabel] {deepseek-v4-pro}
set ::auto_comment::openaiUrl "http://remote.example"
set ::auto_comment::openaiKey "k"
checkEq "a key over cleartext http is not a usable model" \
    [::auto_comment::activeModelLabel] ""
set ::auto_comment::openaiUrl "https://api.deepseek.com"
set ::auto_comment::openaiKey ""
set ::auto_comment::provider bogus
checkEq "an unknown provider has no label" [::auto_comment::activeModelLabel] ""

# ------------------------------------------------------------------ endpoints --
puts "\n== endpoint joins =="
set ::auto_comment::provider openai
foreach {label url want} {
    "bare host"        "https://api.deepseek.com"                       "https://api.deepseek.com/v1/chat/completions"
    "trailing slash"   "https://api.deepseek.com/"                      "https://api.deepseek.com/v1/chat/completions"
    "with /v1"         "https://api.openai.com/v1"                      "https://api.openai.com/v1/chat/completions"
    "with /v1/"        "https://api.openai.com/v1/"                     "https://api.openai.com/v1/chat/completions"
    "pasted full URL"  "https://api.deepseek.com/v1/chat/completions"   "https://api.deepseek.com/v1/chat/completions"
    "pasted full URL/" "https://api.deepseek.com/v1/chat/completions/"  "https://api.deepseek.com/v1/chat/completions"
    "gemini root"      "https://generativelanguage.googleapis.com/v1beta/openai" \
                       "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions"
    "gemini full"      "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions" \
                       "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions"
} {
    set ::auto_comment::openaiUrl $url
    checkEq "openai $label" [::auto_comment::chatEndpoint] $want
}

set ::auto_comment::provider opencode
checkEq "opencode endpoint" [::auto_comment::chatEndpoint] \
    {https://opencode.ai/inference/openai/v1/chat/completions}

set ::auto_comment::provider ollama
checkEq "ollama cloud speaks the native chat endpoint" [::auto_comment::chatEndpoint] \
    {https://ollama.com/api/chat}
checkEq "and its model list is api/tags" \
    "$::auto_comment::ollamaBase/tags" {https://ollama.com/api/tags}
check "ollama cloud offers default models" \
    [expr {[llength [::auto_comment::modelChoices ollama]] > 0}] \
    [::auto_comment::modelChoices ollama]

set ::auto_comment::provider local
set ::auto_comment::localUrl "http://localhost:11434/"
checkEq "local endpoint" [::auto_comment::chatEndpoint] {http://localhost:11434/api/chat}

puts "\n== model-list URLs =="
foreach {label url want} {
    "bare host"       "https://api.deepseek.com"                     "https://api.deepseek.com/v1/models"
    "with /v1"        "https://api.openai.com/v1"                    "https://api.openai.com/v1/models"
    "pasted endpoint" "https://api.deepseek.com/v1/chat/completions" "https://api.deepseek.com/v1/models"
    "local style"     "http://localhost:8000/v1"                     "http://localhost:8000/v1/models"
    "gemini root"     "https://generativelanguage.googleapis.com/v1beta/openai" \
                      "https://generativelanguage.googleapis.com/v1beta/openai/models"
} {
    checkEq "models for $label" [::auto_comment::modelsUrl $url] $want
}

puts "\n== model-list lookup targets =="
set t1 [::auto_comment::modelListTargets "https://api.deepseek.com" ]
checkEq "two targets, url and regex each" [llength $t1] 4
checkEq "first target is /v1/models" [lindex $t1 0] {https://api.deepseek.com/v1/models}
checkEq "its regex asks for ids" [lindex $t1 1] {"id"\s*:\s*"([^"]+)"}
checkEq "second target is the ollama path" [lindex $t1 2] {https://api.deepseek.com/api/tags}
checkEq "single target when a URL is given" \
    [llength [::auto_comment::modelListTargets "" "https://opencode.ai/inference/v1/models"]] 2
checkEq "the explicit URL is used verbatim" \
    [lindex [::auto_comment::modelListTargets "" "https://opencode.ai/inference/v1/models"] 0] \
    {https://opencode.ai/inference/v1/models}
checkEq "no base and no URL means nothing to try" [::auto_comment::modelListTargets ""] {}

# api/tags carries a capabilities list per model, which /v1/models does not.
# clef:27b is decision/vision only: offering it would only produce a failed chat
# request.
puts "\n== ollama cloud model list =="
set tags {{"models":[{"name":"glm-5.3","model":"glm-5.3","modified_at":"2026-10-06T06:00:00-07:00","size":0,"digest":"abc","details":{"parent_model":"","format":"","family":"","families":null,"parameter_size":"","quantization_level":""},"capabilities":["completion","thinking","tools"]},{"name":"clef:27b","model":"clef:27b","modified_at":"2026-10-06T06:00:00-07:00","size":0,"digest":"def","details":{"parent_model":"","format":"","family":"","families":null,"parameter_size":"","quantization_level":""},"capabilities":["decision","vision"]},{"name":"deepseek-v4.1-flash:1017","model":"deepseek-v4.1-flash:1017","modified_at":"2026-10-06T06:00:00-07:00","size":0,"digest":"ghi","details":{"parent_model":"","format":"","family":"","families":null,"parameter_size":"","quantization_level":""},"capabilities":["completion","thinking","tools","vision"]}]}}
checkEq "only models that can chat are offered" \
    [::auto_comment::parseOllamaTags $tags] {deepseek-v4.1-flash:1017 glm-5.3}
checkEq "a server without capabilities keeps every model" \
    [::auto_comment::parseOllamaTags {{"models":[{"name":"qwen3:8b","model":"qwen3:8b"}]}}] {qwen3:8b}
# ... but a list where every entry *was* parsed and every one filtered out stays
# empty: the fallback is for a shape the parser could not read, not for models
# that cannot answer a chat request. Offering clef:27b only produces a failure.
checkEq "a list with nothing that can chat stays empty" \
    [::auto_comment::parseOllamaTags {{"models":[{"name":"clef:27b","capabilities":["decision","vision"]}]}}] {}
checkEq "an unreadable shape still falls back to every name" \
    [::auto_comment::parseOllamaTags {{"models": [{"name": "qwen3:8b"}, {"name": "glm-5.3"}]}}] \
    {glm-5.3 qwen3:8b}
# The same document, pretty-printed, must go through the same filter: whitespace
# is not a different shape, and the all-names fallback does not look at
# capabilities.
set prettyTags {{"models": [
  {"name": "clef:27b", "capabilities": ["decision", "vision"]},
  {"name": "glm-5.3", "capabilities": ["completion", "thinking"]}
]}}
checkEq "whitespace does not bypass the capability filter" \
    [::auto_comment::parseOllamaTags $prettyTags] {glm-5.3}
checkEq "and a pretty list with nothing that can chat stays empty" \
    [::auto_comment::parseOllamaTags {{"models": [
  {"name": "clef:27b", "capabilities": ["decision", "vision"]}
]}}] {}
# Key order is not significant either: `model` often comes before `name`, and
# splitting on the object's first property sent that shape to the fallback.
checkEq "key order does not bypass the capability filter" \
    [::auto_comment::parseOllamaTags {{"models":[{"model":"clef:27b","name":"clef:27b","capabilities":["decision","vision"]},{"model":"glm-5.3","name":"glm-5.3","capabilities":["completion"]}]}}] \
    {glm-5.3}

# -------------------------------------------------------------------- request --
puts "\n== request bodies =="
set ::auto_comment::provider opencode
set ::auto_comment::opencodeModel "glm-5.3-flash"
set body [::auto_comment::chatBody {Say "hi"} 600]
check "opencode sends its own model" [string match {*"model":"glm-5.3-flash"*} $body] $body
check "opencode uses max_tokens" [string match {*"max_tokens":600*} $body] $body
check "prompt quotes escaped" [expr {[string first {Say \"hi\"} $body] >= 0}] $body

set ::auto_comment::provider pgs
set ::auto_comment::pgsModel "glm-5.3"
set ::auto_comment::pgsKey "pgs-key"
set ::auto_comment::reasoningEffort "model default"
checkEq "Phoenix Grove posts to its own chat endpoint" \
    [::auto_comment::chatEndpoint] "https://api.pgsgrove.com/v1/chat/completions"
set body [::auto_comment::chatBody "x" 300]
check "Phoenix Grove sends its own model" [string match {*"model":"glm-5.3"*} $body] $body
check "Phoenix Grove uses max_tokens" [string match {*"max_tokens":300*} $body] $body
set body [::auto_comment::chatBody "x" 0]
check "with no caller cap Phoenix Grove asks for its documented 32768 maximum" \
    [string match {*"max_tokens":32768*} $body] $body
set conv [list [dict create role user content "question"] \
    [dict create role assistant content "first half"] \
    [dict create role user content "go on"]]
set body [::auto_comment::chatBody "question" 0 $conv "none"]
check "a continuation turn sends the conversation" \
    [string match {*"messages":\[{"role":"user","content":"question"},{"role":"assistant","content":"first half"},{"role":"user","content":"go on"}\]*} $body] $body
check "Phoenix Grove continuation turns thinking off" \
    [string match {*"reasoning_effort":"none"*} $body] $body
check "and still asks for the documented maximum" \
    [string match {*"max_tokens":32768*} $body] $body
checkEq "the continuation effort is none on Phoenix Grove" \
    [::auto_comment::continuationEffort] none
set ::auto_comment::provider openai
checkEq "and the settings' own effort elsewhere" [::auto_comment::continuationEffort] ""
set ::auto_comment::openaiUrl "https://example.com"
set ::auto_comment::openaiModel "m"
set body [::auto_comment::chatBody "question" 0 $conv ""]
check "a generic channel also sends the conversation" \
    [string match {*"role":"assistant","content":"first half"*} $body] $body
check "with no max_tokens when uncapped" \
    [expr {![string match {*max_tokens*} $body]}] $body
set gbody [::auto_comment::geminiBody "question" $conv]
check "Gemini calls the assistant turn model" \
    [string match {*"role":"model","parts":\[{"text":"first half"}\]*} $gbody] $gbody
set dbody [::auto_comment::deepseekBody "question" $conv "none"]
check "DeepSeek sends the conversation" \
    [string match {*"role":"assistant","content":"first half"*} $dbody] $dbody
checkEq "DeepSeek continuation sends the override effort" \
    [string match {*"reasoning_effort":"none"*} $dbody] 1
checkEq "a continuation keeps a boundary cut inside a word intact" \
    [::auto_comment::mergeAnswer "The posi" "tion."] "The position."
checkEq "and keeps the space the continuation wrote" \
    [::auto_comment::mergeAnswer "The knight" " goes to f3."] "The knight goes to f3."
checkEq "and joins punctuation without adding a space" \
    [::auto_comment::mergeAnswer "The knight" ". Next"] "The knight. Next"
checkEq "the captured provider drives continuation effort" \
    [::auto_comment::continuationEffort [dict create ::auto_comment::provider pgs]] none
checkEq "not the live setting when the snapshot names another" \
    [::auto_comment::continuationEffort [dict create ::auto_comment::provider openai]] ""
set ::auto_comment::provider openai
set body [::auto_comment::chatBody "x" 0]
check "a generic OpenAI-compatible endpoint still sends no max_tokens when uncapped" \
    [expr {![string match {*max_tokens*} $body]}] $body
set ::auto_comment::provider pgs
check "Phoenix Grove sends a bearer header" \
    [string match {*Bearer*} [::auto_comment::chatAuth]]
checkEq "Phoenix Grove's models come from the Ollama-style /api/tags" \
    [::auto_comment::providerModelTargets pgs] [list "https://api.pgsgrove.com/api/tags"]
checkEq "the :latest tag is stripped from those names" \
    [::auto_comment::stripLatestTag {glm-5.3:latest kimi-k3:latest kimi-k3}] {glm-5.3 kimi-k3}

set ::auto_comment::provider openai
set ::auto_comment::openaiModel "deepseek-v4-pro"
set body [::auto_comment::chatBody "x" 300]
check "openai sends its own model" [string match {*"model":"deepseek-v4-pro"*} $body] $body

set ::auto_comment::provider local
set ::auto_comment::localModel "qwen3:8b"
set body [::auto_comment::chatBody "x" 300]
check "local uses num_predict" [string match {*"num_predict":300*} $body] $body
check "local body has no max_tokens" [expr {![string match {*max_tokens*} $body]}] $body

# A hosted Ollama model id carries a tag ("deepseek-v4.1-flash:1017"); the colon
# is part of the id and must reach the request untouched. The channel speaks the
# native API, so the budget is Ollama's num_predict, not max_tokens.
set ::auto_comment::provider ollama
set ::auto_comment::ollamaModel "deepseek-v4.1-flash:1017"
set body [::auto_comment::chatBody "x" 300]
check "ollama cloud sends its own model, tag included" \
    [string match {*"model":"deepseek-v4.1-flash:1017"*} $body] $body
check "ollama cloud uses the native body shape" \
    [string match {*"num_predict":300*} $body] $body
check "ollama cloud body has no max_tokens" \
    [expr {![string match {*max_tokens*} $body]}] $body
check "ollama cloud sends a bearer header" \
    [string match {*Bearer*} [::auto_comment::chatAuth]]

set ::auto_comment::provider opencode
checkEq "providerModel follows the provider" [::auto_comment::providerModel] "glm-5.3-flash"

# ----------------------------------------------------------------------- auth --
puts "\n== auth =="
set ::auto_comment::provider opencode
set ::auto_comment::opencodeKey "oc-key"
checkEq "opencode sends its key" [::auto_comment::chatAuth] {Authorization: Bearer oc-key}

set ::auto_comment::provider openai
set ::auto_comment::openaiKey "sk-key"
set ::auto_comment::openaiUrl "https://api.openai.com/v1"
checkEq "openai over https" [::auto_comment::chatAuth] {Authorization: Bearer sk-key}
set ::auto_comment::openaiUrl "http://10.0.0.5:8000"
checkEq "openai key never over cleartext" [::auto_comment::chatAuth] {}
set ::auto_comment::openaiUrl "http://127.0.0.1:8000"
checkEq "openai key allowed to loopback" [::auto_comment::chatAuth] {Authorization: Bearer sk-key}

set ::auto_comment::provider local
set ::auto_comment::localUrl "http://localhost:11434"
set ::auto_comment::localModel "m"
checkEq "local is never sent the cloud key" [::auto_comment::chatAuth] {}

# the guard that queryChat applies only to the openai provider, exercised here
# in isolation so the test never shells out to curl
set ::auto_comment::openaiUrl "http://10.0.0.5:8000"
set ::auto_comment::openaiKey "sk-key"
check "cleartext refused for a remote http endpoint" \
    [expr {[::auto_comment::cleartextKeyError $::auto_comment::openaiUrl $::auto_comment::openaiKey] ne ""}]

# --------------------------------------------------------------------- replies --
puts "\n== replies and errors =="
set openaiReply {{"id":"x","choices":[{"index":0,"message":{"role":"assistant","content":"Rook takes e5."},"finish_reason":"stop"}]}}
checkEq "openai reply" [::auto_comment::replyText $openaiReply] {Rook takes e5.}

set ollamaReply {{"model":"m","message":{"role":"assistant","content":"Castle early."},"done":true}}
checkEq "ollama reply" [::auto_comment::replyText $ollamaReply] {Castle early.}

set reasoner {{"choices":[{"message":{"role":"assistant","reasoning_content":"thinking about the pawn structure","content":"The knight goes to f3."}}]}}
checkEq "reasoning is not the answer" [::auto_comment::replyText $reasoner] {The knight goes to f3.}

# The hosted service answers in the native shape, with thinking in its own
# field: the answer is what gets written, never the reasoning.
set cloudReply {{"model":"deepseek-v4.1-flash:1017","created_at":"2026-10-06T06:00:00Z","message":{"role":"assistant","content":"The knight goes to f3.","thinking":"the pawn structure suggests"},"done":true,"done_reason":"stop","eval_count":42}}
checkEq "a native cloud reply keeps the answer, not the thinking" \
    [::auto_comment::replyText $cloudReply] {The knight goes to f3.}
checkEq "a native cloud error body is read" \
    [::auto_comment::replyError {{"error":"Unauthorized"}}] {Unauthorized}

checkEq "escapes decoded" \
    [::auto_comment::replyText {{"choices":[{"message":{"content":"line1\nline2 \"q\" and \\ slash"}}]}}] \
    "line1\nline2 \"q\" and \\ slash"

# A backslash escaped for JSON must survive as a backslash, not be re-read as
# an escape: this is what the string map in front of subst used to break.
checkEq "escaped backslash before n stays literal" \
    [::auto_comment::replyText {{"choices":[{"message":{"content":"path C:\\new here"}}]}}] \
    {path C:\new here}
checkEq "two escaped backslashes stay two" \
    [::auto_comment::replyText {{"choices":[{"message":{"content":"two \\\\ slashes"}}]}}] \
    {two \\ slashes}

checkEq "no error in a good reply" [::auto_comment::replyError $openaiReply] {}
checkEq "opencode auth error" \
    [::auto_comment::replyError {{"type":"error","error":{"type":"AuthError","message":"Missing API key."}}}] \
    {Missing API key.}
checkEq "deepseek error object" \
    [::auto_comment::replyError {{"error":{"message":"Insufficient Balance","type":"unknown_error"}}}] \
    {Insufficient Balance}
checkEq "bare string error" \
    [::auto_comment::replyError {{"error":"model not found"}}] {model not found}
check "unshaped error still explains itself" \
    [string match {API error:*} [::auto_comment::replyError {{"error":{"weird":true}}}]] \
    [::auto_comment::replyError {{"error":{"weird":true}}}]

checkEq "markdown stripped" \
    [::auto_comment::finishReply {{"choices":[{"message":{"content":"**Nf3** is best."}}]}}] \
    {Nf3 is best.}
checkEq "lowercase SAN repaired" \
    [::auto_comment::finishReply {{"choices":[{"message":{"content":"the knight goes nf3"}}]}}] \
    {the knight goes Nf3}

# --------------------------------------------- the key never rides in argv ----
puts "\n== auth goes to curl in a file, never in its arguments =="

# Replace exec so nothing leaves the machine, and record what curl would have
# been given. A key in argv is readable by any local user via ps or /proc.
#
# The transport asks curl for the body in a file (-o) and the status code on
# stdout (-w), so the stub does the same: $::fakeBody lands in the file and
# $::fakeStatus is what the command returns.
rename exec ::real_exec
set ::lastArgv {}
set ::lastCfg ""
set ::lastCfgText ""
set ::lastCfgMode 0
set ::fakeBody "{}"
set ::fakeStatus "200"
set ::fakeCurlVersion "curl 8.23.0 (x86_64-pc-linux-gnu)"
set ::fakeStderr ""
set ::fakeExecError ""
set ::lastOutFile ""
proc exec {args} {
    set ::lastArgv $args
    # post303Flag probes `curl --version`; answer with the fake version.
    if {[lsearch -exact $args --version] >= 0} { return $::fakeCurlVersion }
    # A per-target answer, for the runs where two targets must answer
    # differently: a local server that serves /api/tags and one that does not
    # are the same channel. The URL is the last http(s) word: a redirection
    # ("2>@1") can follow it, and it is not the target.
    set target ""
    foreach a $args {
        if {[regexp {^https?://} $a]} { set target $a }
    }
    set body $::fakeBody
    set fail $::fakeExecError
    set status $::fakeStatus
    if {[info exists ::fakeBodyFor($target)]} { set body $::fakeBodyFor($target) }
    if {[info exists ::fakeFailFor($target)]} { set fail $::fakeFailFor($target) }
    if {[info exists ::fakeStatusFor($target)]} { set status $::fakeStatusFor($target) }
    # --fail makes curl exit non-zero on a 4xx/5xx; the stub has to model it or
    # a test cannot tell a 404 body from an answer.
    if {[lsearch -exact $args --fail] >= 0 \
        && [string is integer -strict $status] && $status >= 400} {
        set fail "curl: (22) The requested URL returned error: $status"
    }
    set idx [lsearch -exact $args --config]
    if {$idx >= 0} {
        set ::lastCfg [lindex $args [expr {$idx + 1}]]
        if {![catch {
            set fh [open $::lastCfg r]
            set ::lastCfgText [read $fh]
            close $fh
            file stat $::lastCfg st
            set ::lastCfgMode [expr {$st(mode) & 0o777}]
        }]} {}
    }
    set eidx [lsearch -exact $args 2>]
    if {$eidx >= 0} {
        set fh [open [lindex $args [expr {$eidx + 1}]] w]
        puts -nonewline $fh $::fakeStderr
        close $fh
    }
    set oidx [lsearch -exact $args -o]
    if {$oidx >= 0} {
        set ::lastOutFile [lindex $args [expr {$oidx + 1}]]
        set fh [open $::lastOutFile w]
        puts -nonewline $fh $body
        close $fh
        # a non-zero curl exit is what Tcl turns into an error; the stub can
        # reproduce one, including the message Tcl appends to stdout
        if {$fail ne ""} { error $fail }
        return $::fakeStatus
    }
    # without -o curl writes the body to stdout, which is how the model-list
    # fetch reads it
    if {$fail ne ""} { error $fail }
    return $body
}

set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.example.com"
set ::auto_comment::openaiKey "sk-secret-value"
set ::auto_comment::openaiModel "m"
set ::fakeBody {{"choices":[{"message":{"content":"Fine."}}]}}
set ::fakeStatus "200"
set ::lastArgv {}
set ::lastCfg ""
set ::reply [::auto_comment::queryChat "hi" 50]
checkEq "the request still returns its text" $reply {Fine.}
check "a config file carried the header" [expr {[lsearch -exact $::lastArgv --config] >= 0}] $::lastArgv
check "the key is not in argv" \
    [expr {[string first "sk-secret-value" [join $::lastArgv " "]] < 0}] $::lastArgv
checkEq "the config holds the bearer header" $::lastCfgText \
    "header = \"Authorization: Bearer sk-secret-value\"\n"
if {$::tcl_platform(platform) eq "windows"} {
    puts "  skip auth-file permissions are not a POSIX mode on this platform"
} else {
    checkEq "the auth file is owner-only" [format %04o $::lastCfgMode] 0600
}
check "the auth file is deleted after the request" \
    [expr {$::lastCfg ne "" && ![file exists $::lastCfg]}] $::lastCfg

# the OpenCode channel uses the same transport and must behave the same way
set ::auto_comment::provider opencode
set ::auto_comment::opencodeKey "oc-secret-value"
set ::auto_comment::opencodeModel "glm-5.3-flash"
set ::lastArgv {}
::auto_comment::queryChat "hi" 50
check "opencode key is not in argv" \
    [expr {[string first "oc-secret-value" [join $::lastArgv " "]] < 0}] $::lastArgv

# and so does the native DeepSeek path
set ::auto_comment::provider deepseek
set ::auto_comment::deepseekApiKey "ds-secret-value"
set ::auto_comment::deepseekModel "deepseek-v4-pro"
set ::lastArgv {}
::auto_comment::queryDeepSeek "hi"
check "deepseek key is not in argv" \
    [expr {[string first "ds-secret-value" [join $::lastArgv " "]] < 0}] $::lastArgv

# loading a model list sends the key too
set ::fakeBody {{"object":"list","data":[{"id":"model-a"},{"id":"model-b"}]}}
set ::lastArgv {}
set models [::auto_comment::fetchUrlModels "https://api.example.com" "sk-secret-value"]
checkEq "the model list came back" $models {model-a model-b}
check "the model-list key is not in argv" \
    [expr {[string first "sk-secret-value" [join $::lastArgv " "]] < 0}] $::lastArgv
check "the model-list auth file is deleted" \
    [expr {![file exists $::lastCfg]}] $::lastCfg

# the hosted channel asks api/tags, and its key stays out of argv like every other
set ::fakeBody $tags
set ::lastArgv {}
set ::auto_comment::ollamaKey "ollama-secret-value"
set models [::auto_comment::fetchOllamaModels]
checkEq "the hosted list is the chat-capable subset" $models {deepseek-v4.1-flash:1017 glm-5.3}
check "it asks api/tags" \
    [string match {*ollama.com/api/tags*} [join $::lastArgv { }]] $::lastArgv
check "the hosted key is not in argv" \
    [expr {[string first "ollama-secret-value" [join $::lastArgv { }]] < 0}] $::lastArgv
set ::auto_comment::ollamaKey ""

# ------------------------------------------ the local channel's own model list --
# The local channel speaks the same native API as the hosted one, so it asks
# /api/tags and keeps the same chat-capable subset. /v1/models is the list that
# would offer an embedding model the chat endpoint cannot use.
puts "\n== local channel model list =="
set ::auto_comment::localUrl "http://localhost:11434"
set ::fakeBody {{"models":[{"name":"qwen3:8b","capabilities":["completion","tools"]},{"name":"nomic-embed-text:latest","capabilities":["embedding"]},{"name":"glm-5.3","capabilities":["completion"]}]}}
set ::fakeStatus "200"
set ::lastArgv {}
lassign [::auto_comment::localModelList] localModels localTargets
checkEq "the local list drops what cannot chat" $localModels {glm-5.3 qwen3:8b}
checkEq "and only the native list was asked" $localTargets {http://localhost:11434/api/tags}
check "the request went to the local server" \
    [string match {*localhost:11434/api/tags*} [join $::lastArgv { }]] $::lastArgv
check "the local list never asks ollama.com" \
    [expr {[string first "ollama.com" [join $::lastArgv { }]] < 0}] $::lastArgv

# A local Ollama whose only models cannot chat has nothing to offer. The empty
# answer is the honest one: falling back to the unfiltered list would offer the
# embedding model again.
set ::fakeBody {{"models":[{"name":"nomic-embed-text:latest","capabilities":["embedding"]}]}}
lassign [::auto_comment::localModelList] localModels localTargets
checkEq "an Ollama with nothing that can chat stays empty" $localModels {}
checkEq "... and no fallback list was tried" $localTargets {http://localhost:11434/api/tags}

# LM Studio, vLLM and the like do not serve /api/tags at all: the generic list
# is used instead, and the failure warning can then name both paths.
unset -nocomplain ::fakeBodyFor ::fakeFailFor
set ::fakeFailFor(http://localhost:11434/api/tags) \
    "curl: (22) The requested URL returned error: 404"
set ::fakeBodyFor(http://localhost:11434/v1/models) \
    {{"object":"list","data":[{"id":"qwen3:8b"},{"id":"nomic-embed-text:latest"}]}}
lassign [::auto_comment::localModelList] localModels localTargets
checkEq "a server without api/tags falls back to /v1/models" \
    $localModels {nomic-embed-text:latest qwen3:8b}
checkEq "and the targets name both paths it tried" $localTargets \
    {http://localhost:11434/v1/models http://localhost:11434/api/tags}
unset -nocomplain ::fakeBodyFor ::fakeFailFor

# The same server answering /api/tags with a 404 body (not a curl error): with
# --fail that is a failed request, so the generic list is still tried. Without
# it curl exits 0 and the empty filtered list looked like an answer.
set ::fakeStatusFor(http://localhost:11434/api/tags) 404
set ::fakeBodyFor(http://localhost:11434/api/tags) {{"error":"not found"}}
set ::fakeBodyFor(http://localhost:11434/v1/models) \
    {{"object":"list","data":[{"id":"qwen3:8b"}]}}
lassign [::auto_comment::localModelList] localModels localTargets
checkEq "a 404 from api/tags still falls back" $localModels {qwen3:8b}
checkEq "and names both paths it tried" $localTargets \
    {http://localhost:11434/v1/models http://localhost:11434/api/tags}
unset -nocomplain ::fakeStatusFor ::fakeBodyFor

# A 200 that is not a tags list (a gateway's web UI answers unknown paths with
# HTML): the native list did not answer, so the generic one is still tried. A
# valid empty {"models":[]} is different and must not fall back.
set ::fakeStatusFor(http://localhost:11434/api/tags) 200
set ::fakeBodyFor(http://localhost:11434/api/tags) \
    {<!doctype html><html><body>not found</body></html>}
set ::fakeBodyFor(http://localhost:11434/v1/models) \
    {{"object":"list","data":[{"id":"qwen3:8b"}]}}
lassign [::auto_comment::localModelList] localModels localTargets
checkEq "a 200 that is not a tags list falls back" $localModels {qwen3:8b}
checkEq "and names both paths" $localTargets \
    {http://localhost:11434/v1/models http://localhost:11434/api/tags}
set ::fakeBodyFor(http://localhost:11434/api/tags) {{"models":[]}}
lassign [::auto_comment::localModelList] localModels localTargets
checkEq "a valid empty tags list does not fall back" $localModels {}
checkEq "and only the native list is named" $localTargets {http://localhost:11434/api/tags}
unset -nocomplain ::fakeStatusFor ::fakeBodyFor ::fakeFailFor

# The hosted channel must not read the local server's list, and the local one
# must not read ollama.com's: the two channels are separate settings.
set ::auto_comment::localUrl "http://127.0.0.1:11434"
set ::fakeBody {{"models":[{"name":"glm-5.3","capabilities":["completion"]}]}}
set ::lastArgv {}
::auto_comment::fetchOllamaModels
check "the hosted list asks ollama.com" \
    [string match {*ollama.com/api/tags*} [join $::lastArgv { }]] $::lastArgv
check "the hosted list never asks the local server" \
    [expr {[string first "127.0.0.1" [join $::lastArgv { }]] < 0}] $::lastArgv
set ::lastArgv {}
::auto_comment::localModelList
check "the local list asks the local server" \
    [string match {*127.0.0.1:11434/api/tags*} [join $::lastArgv { }]] $::lastArgv
check "the local list never asks ollama.com" \
    [expr {[string first "ollama.com" [join $::lastArgv { }]] < 0}] $::lastArgv

# ------------------------------------------- a failure says what happened ----
puts "\n== a failed request says what happened =="

# A base typed without the scheme answers 301 with no body at all. That used to
# be reported as "the endpoint returned no text (check the model name)", which
# sent the user looking at the model name for a URL mistake.
checkEq "a redirect is named as a redirect" \
    [::auto_comment::emptyReplyError 301 ""] \
    "the endpoint redirected (HTTP 301) instead of answering: use the URL it points at, usually the https form"
checkEq "an empty body names the status" \
    [::auto_comment::emptyReplyError 200 ""] \
    "the endpoint answered HTTP 200 with an empty body"
checkEq "a body that is not a chat reply is quoted" \
    [::auto_comment::emptyReplyError 200 "<html>nope</html>"] \
    "the endpoint answered HTTP 200 with something that is not a chat reply: <html>nope</html>"
checkEq "an empty message still blames the model" \
    [::auto_comment::emptyReplyError 200 {{"choices":[{"message":{"content":""}}]}}] \
    "the endpoint returned no text (check the model name)"
# A reasoning model that spends its budget thinking answers with empty content:
# that is a budget problem, not a wrong model name.
checkEq "a truncated native reply is a budget problem" \
    [::auto_comment::emptyReplyError 200 {{"message":{"role":"assistant","content":"","thinking":"long reasoning"},"done":true,"done_reason":"length"}}] \
    "the model used its whole output budget before writing an answer (the reply was cut off): raise the token limit or pick a model that does not think first"
checkEq "the openai shape says the same" \
    [::auto_comment::emptyReplyError 200 {{"choices":[{"message":{"content":""},"finish_reason":"length"}]}}] \
    "the model used its whole output budget before writing an answer (the reply was cut off): raise the token limit or pick a model that does not think first"
checkEq "no status at all is its own case" \
    [::auto_comment::emptyReplyError "" ""] \
    "the endpoint answered nothing (no HTTP status): check the endpoint URL"

# A reply cut at the limit is not always empty: content that stopped mid-way
# reads like a short answer, so the transport records the fact for the caller
# that wrote the question (the review's prose queue) instead of guessing from
# the punctuation.
check "a reply cut at the limit is recorded as cut" \
    [::auto_comment::noteCut {{"choices":[{"message":{"content":"White stood better"},"finish_reason":"length"}]}}]
check "the ollama shape says it too" \
    [::auto_comment::noteCut {{"message":{"content":"White stood"},"done_reason":"length"}}]
check "gemini's limit is the same stop" \
    [::auto_comment::noteCut {{"candidates":[{"content":{"parts":[{"text":"White"}]},"finishReason":"MAX_TOKENS"}]}}]
check "a whole answer is not a cut" \
    [expr {![::auto_comment::noteCut {{"choices":[{"message":{"content":"White stood better."},"finish_reason":"stop"}]}}]}]
check "and the flag follows the last reply" \
    [expr {$::auto_comment::cutOff == 0}] $::auto_comment::cutOff

checkEq "an unauthorised reply with no key says so" \
    [::auto_comment::replyFailure 401 {{"error":{"message":"Unauthorized"}}} 0] \
    "ERROR: Unauthorized (no API key was sent)"
checkEq "an unauthorised reply with a key stays plain" \
    [::auto_comment::replyFailure 401 {{"error":{"message":"Unauthorized"}}} 1] \
    "ERROR: Unauthorized"
checkEq "a 404 body is quoted" \
    [::auto_comment::replyFailure 404 "Not Found" 0] \
    "ERROR: the endpoint answered HTTP 404: Not Found"
# A 5xx is the gateway failing, and the status has to survive the provider's own
# message: a caller that retries a failed upstream cannot do it from
# "The request could not be completed. Please try again.".
checkEq "a 502 keeps its status in front of the provider's message" \
    [::auto_comment::replyFailure 502 {{"error":{"message":"The request could not be completed. Please try again.","code":"upstream_error"}}} 1] \
    "ERROR: the endpoint answered HTTP 502: The request could not be completed. Please try again."
checkEq "and an empty 502 body still names the status" \
    [::auto_comment::replyFailure 503 "" 1] \
    "ERROR: the endpoint answered HTTP 503 with an empty body"
checkEq "a good reply is not a failure" \
    [::auto_comment::replyFailure 200 $openaiReply 1] {}

# end to end through the transport: the status decides, not the body
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.example.com"
set ::auto_comment::openaiModel "m"
set ::fakeBody ""
set ::fakeStatus "301"
checkEq "the transport reports the redirect" [::auto_comment::queryChat "hi" 50] \
    "ERROR: the endpoint redirected (HTTP 301) instead of answering: use the URL it points at, usually the https form"
check "a redirect is followed" [expr {[lsearch -exact $::lastArgv -L] >= 0}] $::lastArgv
check "the POST and its body survive the redirect" \
    [expr {[lsearch -exact $::lastArgv --post301] >= 0 \
        && [lsearch -exact $::lastArgv --post302] >= 0 \
        && [lsearch -exact $::lastArgv --post303] >= 0}] $::lastArgv
check "the body is written to a file, the status read from stdout" \
    [expr {[lsearch -exact $::lastArgv -o] >= 0 && [lsearch -exact $::lastArgv -w] >= 0}] $::lastArgv
# -L resends the prompt body, so an encrypted request must not be allowed to
# redirect into clear text.
check "an https request refuses a cleartext redirect" \
    [expr {[lsearch -exact $::lastArgv --proto-redir] >= 0}] $::lastArgv
set ::auto_comment::openaiUrl "http://127.0.0.1:8000"
::auto_comment::queryChat "hi" 50
check "an http base keeps the default redirect policy" \
    [expr {[lsearch -exact $::lastArgv --proto-redir] < 0}] $::lastArgv
# curl before 7.70 does not know --post303 and refuses the whole command line
# for it, so the flag is offered only when the probe finds a version that has it.
set ::fakeCurlVersion "curl 7.55.1 (Windows) libcurl/7.55.1"
unset -nocomplain ::auto_comment::post303
set ::lastArgv {}
::auto_comment::queryChat "hi" 50
check "an old curl is not offered --post303" \
    [expr {[lsearch -exact $::lastArgv --post303] < 0}] $::lastArgv
check "but still keeps the POST across 301 and 302" \
    [expr {[lsearch -exact $::lastArgv --post301] >= 0 \
        && [lsearch -exact $::lastArgv --post302] >= 0}] $::lastArgv
set ::fakeCurlVersion "curl 8.23.0 (x86_64-pc-linux-gnu)"
unset -nocomplain ::auto_comment::post303

set ::auto_comment::openaiUrl "https://api.example.com"
check "the reply file is deleted after the request" \
    [expr {$::lastOutFile ne "" && ![file exists $::lastOutFile]}] $::lastOutFile

set ::fakeStatus "200"
set ::fakeBody {{"choices":[{"message":{"content":""}}]}}
checkEq "an empty message keeps its own wording" [::auto_comment::queryChat "hi" 50] \
    "ERROR: the endpoint returned no text (check the model name)"

set ::auto_comment::openaiKey ""
set ::fakeStatus "401"
set ::fakeBody {{"error":{"message":"Unauthorized"}}}
checkEq "a keyless 401 says the key was never sent" [::auto_comment::queryChat "hi" 50] \
    "ERROR: Unauthorized (no API key was sent)"

# curl's own reason is kept: -s used to swallow it, so every transport failure
# read "network error or timeout" and nothing else.
set ::fakeStatus "000"
set ::fakeBody ""
set ::fakeStderr "curl: (7) Failed to connect to 127.0.0.1 port 1: Connection refused"
set ::fakeExecError "000child process exited abnormally"
checkEq "a transport failure quotes curl" [::auto_comment::queryChat "hi" 50] \
    "ERROR: request failed: curl: (7) Failed to connect to 127.0.0.1 port 1: Connection refused"

# a redirect that never resolves is a redirect, not a network error
set ::fakeStatus "301"
set ::fakeStderr "curl: (47) Maximum (50) redirects followed"
set ::fakeExecError "301child process exited abnormally"
check "a redirect loop is named as a redirect" \
    [string match {ERROR: the endpoint redirected (HTTP 301)*} [::auto_comment::queryChat "hi" 50]] \
    [::auto_comment::queryChat "hi" 50]
set ::fakeExecError ""
set ::fakeStderr ""
set ::fakeStatus "200"

# ---------------------------------------- a failed model list is one inline line --
puts "\n== a failed model list says why on the inline line =="
# The model list loads itself now: there is no Load Models button and no modal
# warning. The line under the model field carries the outcome, and whatever the
# user typed stays in the field.
proc winfo {args} {
    switch -- [lindex $args 0] {
        toplevel { return .autoCommentConfig }
        exists   { return 1 }
    }
    return 0
}
foreach p {local ollama openai opencode gemini deepseek} {
    set base ".autoCommentConfig.content.$p"
    interp alias {} $base.models {} ::fakeStatusApply $base.models
    interp alias {} $base.model {} ::fakeComboApply $base.model
}
proc ::fakeStatusApply {path sub args} {
    if {$sub eq "configure"} { set ::modelStatus($path) [lindex $args 1] }
    return
}
proc ::fakeComboApply {path sub args} {
    if {$sub eq "configure"} { set ::comboOptions($path) $args }
    if {$sub eq "cget"} { return "" }
    return
}
proc ::statusText {provider} {
    set path ".autoCommentConfig.content.$provider.models"
    if {[info exists ::modelStatus($path)]} { return $::modelStatus($path) }
    return ""
}

set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "http://ollama.com/v1"
set ::auto_comment::openaiKey ""
set ::auto_comment::openaiModel "deepseek-v4.1-flash:1017"
set ::fakeBody ""
set ::fakeStatus "301"
set ::boxes {}
set ::modelStatus(.autoCommentConfig.content.openai.models) ""
set rc [::auto_comment::loadModels .autoCommentConfig.content.openai.model openai]
checkEq "a failed fetch reports failure" $rc 0
check "the outcome is on the inline line, not in a modal box" \
    [expr {[llength $::boxes] == 0}] $::boxes
check "the line says the list could not be loaded" \
    [string match "*Could not load the model list from the endpoint*" [::statusText openai]] \
    [::statusText openai]
check "the inline line names the URL it tried" \
    [string match {*http://ollama.com/v1/models*} [::statusText openai]] \
    [::statusText openai]
# A generic base has two targets, and a local server that only speaks the native
# API failed on both: report both, or the message hides half the attempt.
check "both attempted URLs are named" \
    [expr {([string first {http://ollama.com/v1/models} [::statusText openai]] >= 0) \
        && ([string first {http://ollama.com/api/tags} [::statusText openai]] >= 0)}] \
    [::statusText openai]

# The other channels have one target each. Their branches set a singular
# `target`, which the message never read, so the warning named the provider but
# not the URL - the one line that exposes a wrong base.
foreach prov {opencode gemini} {
    set ::auto_comment::provider $prov
    set ::auto_comment::apiKey "k"
    set ::fakeBody ""
    set ::fakeStatus "500"
    ::auto_comment::loadModels .autoCommentConfig.content.$prov.model $prov
    set want [expr {$prov eq "opencode" \
        ? $::auto_comment::opencodeModelsUrl \
        : "https://generativelanguage.googleapis.com/v1beta/models?pageSize=200"}]
    check "$prov names the URL it tried" \
        [expr {[string first $want [::statusText $prov]] >= 0}] \
        [::statusText $prov]
}

# The Gemini warning used to name the API root, not the request: the list is
# asked with a page size, and anyone reproducing the failure with the bare root
# would get a different answer.
check "gemini names the page size it asked for" \
    [string match {*?pageSize=200*} [::statusText gemini]] \
    [::statusText gemini]

# Load Models on each Ollama channel names that channel's own endpoint: the
# local one reports the local server, the hosted one reports ollama.com, and
# neither reports the other. A user who picked one channel and got the other's
# URL in the warning is looking at the wrong machine.
puts "\n== each Ollama channel reports its own endpoint =="
set ::auto_comment::localUrl "http://localhost:11434"
set ::fakeBody ""
set ::fakeStatus "500"
set ::auto_comment::provider local
::auto_comment::loadModels .autoCommentConfig.content.local.model local
set localMsg [::statusText local]
check "the local message names the local server" \
    [expr {[string first {http://localhost:11434/api/tags} $localMsg] >= 0}] $localMsg
check "the local message never names ollama.com" \
    [expr {[string first "ollama.com" $localMsg] < 0}] $localMsg
set ::auto_comment::provider ollama
set ::auto_comment::ollamaKey "k"
set ::auto_comment::ollamaModel "glm-5.3"
set ::fakeBody ""
set ::fakeStatus "500"
::auto_comment::loadModels .autoCommentConfig.content.ollama.model ollama
set cloudMsg [::statusText ollama]
check "the hosted message names ollama.com" \
    [expr {[string first {https://ollama.com/api/tags} $cloudMsg] >= 0}] $cloudMsg
check "the hosted message never names the local server" \
    [expr {[string first "localhost" $cloudMsg] < 0}] $cloudMsg

# With no endpoint or key the fetch is skipped and the line says which is missing.
puts "\n== no endpoint or key skips the fetch and says which is missing =="
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl ""
set ::auto_comment::openaiModel "typed-by-hand"
checkEq "an empty endpoint is not fetched" \
    [::auto_comment::loadModels .autoCommentConfig.content.openai.model openai] 0
checkEq "and the line asks for the endpoint" [::statusText openai] \
    "Enter an endpoint first to load the model list."
checkEq "the typed model is kept" $::auto_comment::openaiModel "typed-by-hand"
set ::auto_comment::provider ollama
set ::auto_comment::ollamaKey ""
checkEq "a missing key is not fetched" \
    [::auto_comment::loadModels .autoCommentConfig.content.ollama.model ollama] 0
checkEq "and the line asks for the key" [::statusText ollama] \
    "Enter an API key first to load the model list."

# A successful fetch fills the list and clears the line.
puts "\n== a successful fetch fills the list and clears the line =="
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.example.com"
set ::auto_comment::openaiKey ""
set ::auto_comment::openaiModel ""
set ::fakeStatus "200"
set ::fakeBody {{"object":"list","data":[{"id":"model-a"},{"id":"model-b"}]}}
set ::modelStatus(.autoCommentConfig.content.openai.models) "stale"
checkEq "a good list is applied" \
    [::auto_comment::loadModels .autoCommentConfig.content.openai.model openai] 1
checkEq "the inline line is cleared" [::statusText openai] ""
check "the combo offers the endpoint's models" \
    [expr {[string first "model-a" [join $::comboOptions(.autoCommentConfig.content.openai.model)]] >= 0}] \
    $::comboOptions(.autoCommentConfig.content.openai.model)

# ---------------------------------------- the dialog handlers store ids, not labels --
# The combo holds the label and ::auto_comment::provider holds the id the options
# file keeps. The handler is the only place the two meet, and Tk itself needs a
# display, so this stands in for the widget: same three subcommands the dialog
# uses (configure -values, set, get).
puts "\n== the dialog handlers store ids, not labels =="
proc .autoCommentConfig.content.provider {sub args} {
    switch -- $sub {
        configure { set ::comboValues [lindex $args 1]; return }
        set       { set ::comboValue [lindex $args 0]; return }
        get       { return $::comboValue }
        default   { return }
    }
}
proc ::fakeModelCombo {sub args} {
    switch -- $sub {
        configure {
            foreach {key value} $args {
                if {$key eq "-textvariable"} { set ::modelVar $value }
            }
            return
        }
        default { return }
    }
}
proc ::fakeProviderCombo {sub args} {
    switch -- $sub {
        configure { set ::comboValues [lindex $args 1]; return }
        set       { set ::comboValue [lindex $args 0]; return }
        get       { return $::comboValue }
        default   { return }
    }
}
set ::comboValue ""
set ::comboValues {}
# chooseProvider rebuilds the effort field, which would otherwise start a real
# /api/show lookup (the stub curl is not on PATH yet): cache "no thinking
# controls" for both channels' current endpoint and model.
set ::auto_comment::thinkingCache [dict create]
foreach {base model} [list \
        $::auto_comment::ollamaBase $::auto_comment::ollamaModel \
        [::auto_comment::ollamaThinkingBase local] $::auto_comment::localModel] {
    if {$base ne "" && $model ne ""} {
        dict set ::auto_comment::thinkingCache [list $base $model] \
            [dict create status none values {} default ""]
    }
}
set ::auto_comment::provider none
::auto_comment::syncProviderCombo .autoCommentConfig.content.provider
checkEq "the combo shows the stored provider's label" $::comboValue {No model}
checkEq "and offers every label" $::comboValues [::auto_comment::providerLabels]

.autoCommentConfig.content.provider set {Ollama Cloud (hosted)}
::auto_comment::chooseProvider .autoCommentConfig
checkEq "picking the cloud label stores ollama" $::auto_comment::provider ollama
checkEq "and the combo keeps showing it" $::comboValue {Ollama Cloud (hosted)}
.autoCommentConfig.content.provider set {Ollama - local server}
::auto_comment::chooseProvider .autoCommentConfig
checkEq "picking the local label stores local" $::auto_comment::provider local

# A value that is not one of our labels (a stale dialog, a hand-edited file) is
# not a pick: the provider stays put and the display is put back.
.autoCommentConfig.content.provider set Ollama
::auto_comment::chooseProvider .autoCommentConfig
checkEq "an unknown label changes nothing" $::auto_comment::provider local
checkEq "and the combo is put back in step" $::comboValue {Ollama - local server}

# The Game Comment dialog's handler does the same, then rebinds the model field.
set ::comboValue {Ollama Cloud (hosted)}
set ::modelVar ""
::auto_comment::chooseProviderForModel ::fakeProviderCombo ::fakeModelCombo
checkEq "the batch dialog stores the hosted id" $::auto_comment::provider ollama
checkEq "and its model field follows that channel" $::modelVar ::auto_comment::ollamaModel
set ::comboValue {Ollama - local server}
::auto_comment::chooseProviderForModel ::fakeProviderCombo ::fakeModelCombo
checkEq "the batch dialog stores the local id" $::auto_comment::provider local
checkEq "and its model field follows it" $::modelVar ::auto_comment::localModel

# Closing Settings refreshes both combos: a provider changed there must show in
# the dialog that opened it, and the model field must follow it.
set ::auto_comment::provider ollama
set ::comboValue ""
set ::modelVar ""
::auto_comment::refreshAfterSettings ::fakeModelCombo ::fakeProviderCombo
checkEq "the provider label follows Settings" $::comboValue {Ollama Cloud (hosted)}
checkEq "and the model field follows that channel" $::modelVar ::auto_comment::ollamaModel

# ------------------------------------------------------- gateway model filter --
puts "\n== gateway model filter =="
set gatewayIds {glm-5.3 kimi-k3 minimax-m3 deepseek-v4-pro mistral-large-4 qwen3.8-max \
                gpt-6.1-sol claude-sonnet-5 gemini-3.6-flash grok-4.7 muse-spark-1.3 \
                jev-1.13 qwen3.6-plus glm-5.3-flash-free deepseek-v4.1-flash-free \
                big-pickle test}
checkEq "only chat-completions paid models survive" \
    [::auto_comment::chatCompletionsOnly $gatewayIds] \
    {glm-5.3 kimi-k3 minimax-m3 deepseek-v4-pro mistral-large-4 qwen3.8-max}
checkEq "an unknown new model is kept" \
    [::auto_comment::chatCompletionsOnly {brand-new-model}] {brand-new-model}

# ------------------------------------------------------------ request files --
puts "\n== request files =="
set f1 [::auto_comment::writeRequestFile {body one} chat]
set f2 [::auto_comment::writeRequestFile {body two} chat]
check "two calls never share a path" [expr {$f1 ne $f2}] "$f1 / $f2"
check "the body round-trips" [expr {[read [set fh [open $f1 r]]] eq "body one"}] "content"
close $fh
check "name is not predictable" [expr {[file tail $f1] ne "auto_comment_chat.json"}] [file tail $f1]
if {$::tcl_platform(platform) eq "windows"} {
    puts "  skip permissions are not a POSIX mode on this platform"
} else {
    file stat $f1 st
    checkEq "owner-only permissions" [format %04o [expr {$st(mode) & 0o777}]] 0600
}
file delete -force $f1 $f2

# A keyed model-list request must not follow a redirect down to cleartext.
puts "\n== model-list redirects stay encrypted =="
set savedOllamaKey $::auto_comment::ollamaKey
set ::auto_comment::ollamaKey "secret-key"
set ::fakeBody {{"models":[{"name":"glm-5.3","capabilities":["completion"]}]}}
set ::fakeStatus "200"
set ::lastArgv {}
catch {::auto_comment::fetchOllamaModels}
check "the Ollama model list refuses an https downgrade" \
    [expr {[lsearch -exact $::lastArgv --proto-redir] >= 0 \
        && [lindex $::lastArgv [expr {[lsearch -exact $::lastArgv --proto-redir] + 1}]] eq "=https"}] \
    $::lastArgv
set ::auto_comment::ollamaKey $savedOllamaKey
set ::lastArgv {}
catch {::auto_comment::fetchUrlModels "https://api.deepseek.com" "secret-key"}
check "the generic model list refuses it too" \
    [expr {[lsearch -exact $::lastArgv --proto-redir] >= 0}] $::lastArgv

# A host that drops the SYN holds curl for the whole --max-time, once per
# target: the Coach settings dialog sat frozen on "Loading models..." for 20 s
# against a blackholed endpoint. Every model-list request bounds its connect.
puts "\n== every model-list request bounds its connect =="
proc curlFlagValue {argv flag} {
    set i [lsearch -exact $argv $flag]
    if {$i < 0} { return "<absent>" }
    return [lindex $argv [expr {$i + 1}]]
}
set ::fakeStatus "200"
set ::auto_comment::deepseekApiKey "k"
set ::auto_comment::apiKey "k"
set ::auto_comment::openaiKey ""

# The generic list tries two targets; the first that answers is checked, then
# the native fallback the loop reaches when the first one fails.
set ::fakeBody {{"object":"list","data":[{"id":"model-a"}]}}
set ::lastArgv {}
set ::models [::auto_comment::fetchUrlModels "https://api.example.com" ""]
checkEq "the generic list bounds its connect" \
    [curlFlagValue $::lastArgv --connect-timeout] 4
checkEq "and keeps its total limit" [curlFlagValue $::lastArgv --max-time] 10
checkEq "the valid JSON list parses" $::models {model-a}
set ::fakeFailFor(https://api.example.com/v1/models) "curl: (28) timed out"
set ::fakeBodyFor(https://api.example.com/api/tags) \
    {{"models":[{"name":"qwen3:8b","capabilities":["completion"]}]}}
set ::lastArgv {}
set ::models [::auto_comment::fetchUrlModels "https://api.example.com" ""]
checkEq "the native fallback target bounds its connect too" \
    [curlFlagValue $::lastArgv --connect-timeout] 4
checkEq "and its valid JSON list parses" $::models {qwen3:8b}
unset -nocomplain ::fakeFailFor ::fakeBodyFor

# Hosted Ollama, the local server's native list, Gemini and DeepSeek.
set ::fakeBody {{"models":[{"name":"glm-5.3","capabilities":["completion"]}]}}
set ::lastArgv {}
set ::models [::auto_comment::fetchOllamaModels]
checkEq "the Ollama Cloud list bounds its connect" \
    [curlFlagValue $::lastArgv --connect-timeout] 4
checkEq "the Ollama Cloud list parses" $::models {glm-5.3}
set ::auto_comment::localUrl "http://localhost:11434"
set ::lastArgv {}
::auto_comment::localModelList
checkEq "the local server's tag list bounds its connect" \
    [curlFlagValue $::lastArgv --connect-timeout] 4
set ::fakeBody {{"models":[{"name":"models/gemini-3.6-flash"}]}}
set ::lastArgv {}
set ::models [::auto_comment::fetchGeminiModels]
checkEq "the Gemini list bounds its connect" \
    [curlFlagValue $::lastArgv --connect-timeout] 4
checkEq "the Gemini list parses" $::models {gemini-3.6-flash}
check "the Gemini key never rides in curl's argv" \
    [expr {[lsearch -glob $::lastArgv "*x-goog-api-key*"] < 0}] $::lastArgv
check "the Gemini request carries its key in a config file" \
    [expr {[curlFlagValue $::lastArgv --config] ne "<absent>"}]
set ::fakeBody {{"data":[{"id":"deepseek-v4-pro"}]}}
set ::lastArgv {}
set ::models [::auto_comment::fetchDeepSeekModels]
checkEq "the DeepSeek list bounds its connect" \
    [curlFlagValue $::lastArgv --connect-timeout] 4
checkEq "the DeepSeek list parses" $::models {deepseek-v4-pro}
check "the DeepSeek key never rides in curl's argv" \
    [expr {[lsearch -glob $::lastArgv "*Authorization*"] < 0}] $::lastArgv
check "the DeepSeek request carries its key in a config file" \
    [expr {[curlFlagValue $::lastArgv --config] ne "<absent>"}]


# ------------------------------------- request ceiling, idle timeout, streaming --
puts "\n== one request ceiling and one idle timeout reach every transport =="
proc specCurlArg {spec flag {after 1}} {
    set args [dict get $spec args]
    set i [lsearch -exact $args $flag]
    if {$i < 0} { return "<absent>" }
    return [lindex $args [expr {$i + $after}]]
}
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.example.com"
set ::auto_comment::openaiKey "k"
set ::auto_comment::openaiModel "glm-5.3"
set ::auto_comment::requestCeiling 60
set ::auto_comment::idleTimeout 2
set spec [::auto_comment::chatSpec "hi" 50]
checkEq "a 60 s ceiling reaches the curl argv" [specCurlArg $spec --max-time] 60
checkEq "the reply timeout is not curl's average-speed option" \
    [specCurlArg $spec --speed-time] "<absent>"
checkEq "nor its speed limiter" [specCurlArg $spec --speed-limit] "<absent>"
checkEq "and the native side is handed the same values" \
    [list [dict get $spec timeout] [dict get $spec idle]] {60 120}
foreach f {tmpfile replyfile errfile authfile} {
    catch { file delete -force [dict get $spec $f] }
}
set ::auto_comment::requestCeiling 0
set spec [::auto_comment::chatSpec "hi" 50]
checkEq "No limit leaves --max-time off the command line" \
    [specCurlArg $spec --max-time] "<absent>"
foreach f {tmpfile replyfile errfile authfile} {
    catch { file delete -force [dict get $spec $f] }
}
set ::auto_comment::idleTimeout 0
set spec [::auto_comment::chatSpec "hi" 50]
checkEq "idle 0 stays off" [dict get $spec idle] 0
checkEq "and still leaves --speed-time off" [specCurlArg $spec --speed-time] "<absent>"
foreach f {tmpfile replyfile errfile authfile} {
    catch { file delete -force [dict get $spec $f] }
}
set ::auto_comment::requestCeiling 900
set spec [::auto_comment::chatSpec "hi" 50]
checkEq "a 900 s ceiling is carried whole" [dict get $spec timeout] 900
foreach f {tmpfile replyfile errfile authfile} {
    catch { file delete -force [dict get $spec $f] }
}
check "3601 is refused as a stored ceiling" \
    [expr {[::auto_comment::ceilingError 3601] ne ""}]
checkEq "0 is accepted as no limit" [::auto_comment::ceilingError 0] ""
set ::auto_comment::requestCeiling 0
set ::auto_comment::idleTimeout 5

# The blocking path reads the same settings.
set ::auto_comment::requestCeiling 60
set ::auto_comment::idleTimeout 2
set ::fakeStatus "200"
set ::fakeBody {{"choices":[{"message":{"content":"Fine."}}]}}
set ::lastArgv {}
::auto_comment::queryChat "hi" 50
check "queryChat carries the 60 s ceiling" \
    [expr {[lsearch -exact $::lastArgv --max-time] >= 0 \
        && [lindex $::lastArgv [expr {[lsearch -exact $::lastArgv --max-time] + 1}]] == 60}] \
    $::lastArgv
set ::auto_comment::requestCeiling 0
set ::lastArgv {}
::auto_comment::queryChat "hi" 50
check "queryChat with No limit has no --max-time" \
    [expr {[lsearch -exact $::lastArgv --max-time] < 0}] $::lastArgv
set ::auto_comment::requestCeiling 0
set ::auto_comment::idleTimeout 5

# The async Gemini and DeepSeek specs stream and carry the settings too.
set ::auto_comment::provider gemini
set ::auto_comment::apiKey "k"
set ::auto_comment::model "gemini-3.6-flash"
set ::auto_comment::requestCeiling 45
set ::auto_comment::idleTimeout 3
set ::auto_comment::reasoningEffort "LOW"
set gspec [::auto_comment::geminiSpec "hi"]
check "gemini streams through streamGenerateContent?alt=sse" \
    [string match {*:streamGenerateContent?alt=sse} [dict get $gspec url]] [dict get $gspec url]
check "gemini's body asks for thought parts to stream" \
    [string match {*"includeThoughts":true*} [dict get $gspec body]] [dict get $gspec body]
check "gemini carries thinkingLevel and never thinkingBudget" \
    [expr {[string match {*"thinkingLevel":"LOW"*} [dict get $gspec body]] \
        && ![string match {*thinkingBudget*} [dict get $gspec body]]}] [dict get $gspec body]
checkEq "gemini's ceiling and idle reach the transport" \
    [list [dict get $gspec timeout] [dict get $gspec idle]] {45 180}
foreach f {tmpfile replyfile errfile} { catch { file delete -force [dict get $gspec $f] } }
set ::auto_comment::model "gemini-2.5-flash"
set ::auto_comment::reasoningEffort "512"
set gspec [::auto_comment::geminiSpec "hi"]
check "gemini 2.5 carries thinkingBudget and never thinkingLevel" \
    [expr {[string match {*"thinkingBudget":512*} [dict get $gspec body]] \
        && ![string match {*thinkingLevel*} [dict get $gspec body]]}] [dict get $gspec body]
foreach f {tmpfile replyfile errfile} { catch { file delete -force [dict get $gspec $f] } }
set ::auto_comment::model "gemini-3-pro-preview"
set ::auto_comment::reasoningEffort "MEDIUM"
set gspec [::auto_comment::geminiSpec "hi"]
check "a gemini 3 pro request never carries a level it does not accept" \
    [expr {![string match {*thinkingLevel*} [dict get $gspec body]]}] [dict get $gspec body]
foreach f {tmpfile replyfile errfile} { catch { file delete -force [dict get $gspec $f] } }
set ::auto_comment::provider deepseek
set ::auto_comment::deepseekApiKey "k"
set ::auto_comment::deepseekModel "deepseek-v4-pro"
set ::auto_comment::reasoningEffort "high"
set dspec [::auto_comment::deepseekSpec "hi"]
check "deepseek streams" [string match {*"stream":true*} [dict get $dspec body]] [dict get $dspec body]
check "and sends its own reasoning_effort" \
    [string match {*"reasoning_effort":"high"*} [dict get $dspec body]] [dict get $dspec body]
foreach f {tmpfile replyfile errfile authfile} { catch { file delete -force [dict get $dspec $f] } }
set ::auto_comment::requestCeiling 0
set ::auto_comment::idleTimeout 5
set ::auto_comment::reasoningEffort "model default"

puts "\n== streamed replies are reassembled into the answer =="
set openaiSse {data: {"choices":[{"delta":{"role":"assistant","content":""}}]}
data: {"choices":[{"delta":{"reasoning_content":"hidden thinking","content":""}}]}
data: {"choices":[{"delta":{"content":"The knight "}}]}
data: {"choices":[{"delta":{"content":"goes to f3."}}]}
data: {"choices":[{"delta":{},"finish_reason":"stop"}]}
data: [DONE]
}
checkEq "openai SSE concatenates delta content" \
    [::auto_comment::replyText $openaiSse] {The knight goes to f3.}
check "reasoning deltas are not the answer" \
    [expr {[string first "hidden thinking" [::auto_comment::replyText $openaiSse]] < 0}]
checkEq "a complete SSE stream has no error" [::auto_comment::streamError $openaiSse] ""
# OpenAI-compatible streams end at [DONE]; a finish_reason chunk followed by a
# cut is still a cut stream, and its partial text is discarded.
set noDone [string map [list "data: \[DONE\]\n" ""] $openaiSse]
check "finish_reason without the end marker is still an unfinished stream" \
    [string match {ERROR: request failed: the reply stream ended*} \
        [::auto_comment::streamError $noDone]] [::auto_comment::streamError $noDone]
set dsSse {data: {"choices":[{"delta":{"reasoning_content":"ponder","content":null}}]}
data: {"choices":[{"delta":{"content":"Rook takes e5."}}]}
data: {"choices":[{"delta":{},"finish_reason":"stop"}]}
data: [DONE]
}
checkEq "deepseek SSE uses the delta content too" \
    [::auto_comment::deepseekText $dsSse] {Rook takes e5.}
set ollamaNd {{"model":"glm-5.3","message":{"role":"assistant","content":"","thinking":"The"},"done":false}
{"model":"glm-5.3","message":{"role":"assistant","content":"Castle ","thinking":""},"done":false}
{"model":"glm-5.3","message":{"role":"assistant","content":"early."},"done":true,"done_reason":"stop"}}
checkEq "ollama NDJSON concatenates message.content" \
    [::auto_comment::replyText $ollamaNd] {Castle early.}
check "ollama thinking chunks are not the answer" \
    [expr {[string first "The" [::auto_comment::replyText $ollamaNd]] < 0}]
checkEq "a finished ollama stream has no error" [::auto_comment::streamError $ollamaNd] ""
set geminiSse {data: {"candidates":[{"content":{"parts":[{"text":"secret thoughts","thought":true}]}}]}
data: {"candidates":[{"content":{"parts":[{"text":"The rook "}]}}]}
data: {"candidates":[{"content":{"parts":[{"text":"takes e5."}]},"finishReason":"STOP"}],"usageMetadata":{"totalTokenCount":5}}
}
checkEq "gemini SSE skips thought parts" \
    [::auto_comment::geminiText $geminiSse] {The rook takes e5.}
check "the thought text never reaches the answer" \
    [expr {[string first "secret thoughts" [::auto_comment::geminiText $geminiSse]] < 0}]
# A stream cut short is a failed request, and its partial text is discarded.
set cutSse {data: {"choices":[{"delta":{"content":"half an answer"}}]}
}
check "a cut openai stream is reported as failed" \
    [string match {ERROR: request failed: the reply stream ended before it finished} \
        [::auto_comment::streamError $cutSse]] [::auto_comment::streamError $cutSse]
check "a cut deepseek stream is a failed request" \
    [string match {ERROR: request failed:*} [::auto_comment::deepseekText $cutSse]] \
    [::auto_comment::deepseekText $cutSse]
set cutGemini {data: {"candidates":[{"content":{"parts":[{"text":"half"}]}}]}
}
check "a cut gemini stream is a failed request" \
    [string match {ERROR: request failed:*} [::auto_comment::geminiText $cutGemini]] \
    [::auto_comment::geminiText $cutGemini]
set cutNd {{"message":{"role":"assistant","content":"half"},"done":false}}
check "a cut ollama stream is a failed request" \
    [string match {ERROR: request failed:*} [::auto_comment::streamError $cutNd]] \
    [::auto_comment::streamError $cutNd]
# Through the blocking transport: a streamed answer parses, a cut one fails.
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.example.com"
set ::auto_comment::openaiModel "glm-5.3"
set ::fakeStatus "200"
set ::fakeBody $openaiSse
checkEq "queryChat returns the streamed answer" \
    [::auto_comment::queryChat "hi" 50] {The knight goes to f3.}
set ::fakeBody $cutSse
check "queryChat fails a cut stream instead of keeping half" \
    [string match {ERROR: request failed: the reply stream ended*} [::auto_comment::queryChat "hi" 50]] \
    [::auto_comment::queryChat "hi" 50]

puts "\n== reasoning effort uses each provider's own control =="
set ::auto_comment::provider ollama
set ::auto_comment::ollamaKey "k"
set ::auto_comment::ollamaModel "glm-5.3"
set ::auto_comment::reasoningEffort "high"
check "ollama sends think as a named level" \
    [string match {*"think":"high"*} [::auto_comment::chatBody "x" 50]] [::auto_comment::chatBody "x" 50]
set ::auto_comment::reasoningEffort "false"
check "ollama sends a boolean thinking level as a boolean" \
    [string match {*"think":false*} [::auto_comment::chatBody "x" 50]] [::auto_comment::chatBody "x" 50]
set ::auto_comment::reasoningEffort "model default"
check "model default sends no think field" \
    [expr {![string match {*think*} [::auto_comment::chatBody "x" 50]]}] [::auto_comment::chatBody "x" 50]
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.pgsgrove.com/v1"
set ::auto_comment::openaiModel "glm-5.3"
set ::auto_comment::reasoningEffort "medium"
check "openai-compatible sends top-level reasoning_effort" \
    [string match {*"reasoning_effort":"medium"*} [::auto_comment::chatBody "x" 50]] \
    [::auto_comment::chatBody "x" 50]
check "and no nested reasoning object" \
    [expr {![string match {*"reasoning":*} [::auto_comment::chatBody "x" 50]]}] \
    [::auto_comment::chatBody "x" 50]
set ::auto_comment::reasoningEffort "model default"
check "model default sends no reasoning field" \
    [expr {![string match {*reasoning*} [::auto_comment::chatBody "x" 50]]}] [::auto_comment::chatBody "x" 50]
set ::auto_comment::provider deepseek
set ::auto_comment::deepseekModel "deepseek-v4-pro"
set ::auto_comment::reasoningEffort "max"
check "deepseek sends top-level reasoning_effort" \
    [string match {*"reasoning_effort":"max"*} [::auto_comment::deepseekBody "x"]] \
    [::auto_comment::deepseekBody "x"]
set ::auto_comment::reasoningEffort "medium"
check "a value deepseek does not know is not sent" \
    [expr {![string match {*reasoning_effort*} [::auto_comment::deepseekBody "x"]]}] \
    [::auto_comment::deepseekBody "x"]
set ::auto_comment::reasoningEffort "model default"
checkEq "/api/show thinking metadata is read" \
    [::auto_comment::parseOllamaThinking {{"capabilities":["completion","thinking"],"thinking":{"values":["low","high","max"],"default":"max"}}}] \
    [list 1 {low high max} max]
checkEq "a model without thinking metadata answers nothing" \
    [::auto_comment::parseOllamaThinking {{"capabilities":["completion"]}}] [list 0 {} ""]
checkEq "boolean thinking levels are read as strings" \
    [::auto_comment::parseOllamaThinking {{"thinking":{"values":[false,true],"default":true}}}] \
    [list 1 {false true} true]
set ::auto_comment::thinkingCache [dict create \
    [list "https://ollama.com/api" "glm-5.3"] [dict create status ok values {low high max} default max] \
    [list "https://ollama.com/api" "plain"] [dict create status none values {} default ""] \
    [list "https://ollama.com/api" "unread"] [dict create status error values {} default ""]]
set ::auto_comment::provider ollama
set ::auto_comment::ollamaModel "glm-5.3"
set es [::auto_comment::effortSpec ollama]
checkEq "an ollama model with thinking gets a closed combo" \
    [list [dict get $es kind] [dict get $es closed] [dict get $es values]] \
    [list combo 1 {{model default} low high max}]
set ::auto_comment::ollamaModel "plain"
set es [::auto_comment::effortSpec ollama]
checkEq "a model without thinking hides the field" [dict get $es kind] hidden
set ::auto_comment::ollamaModel "unread"
set es [::auto_comment::effortSpec ollama]
checkEq "an unreadable /api/show keeps free text with true/false" \
    [list [dict get $es kind] [dict get $es closed] [dict get $es values]] \
    [list combo 0 {{model default} true false}]
checkEq "Phoenix Grove offers its documented scale" \
    [::auto_comment::pgsEffortChoices] {none minimal low medium high xhigh max}
checkEq "a PGS model the docs say thinks only when asked carries that note" \
    [::auto_comment::pgsEffortNote "deepseek-v4-flash"] \
    "Documented for this model: it does not think by default; choose high or max to turn thinking on."
checkEq "a PGS model that thinks by default carries the other note" \
    [::auto_comment::pgsEffortNote "deepseek-v4.1-flash-1214"] \
    "Documented for this model: it thinks by default; choose none for a fast, direct answer."
checkEq "a PGS model the docs leave unnamed carries no note" \
    [::auto_comment::pgsEffortNote "kimi-k3"] ""
checkEq "the common-name datalist is three names" \
    [::auto_comment::openaiCommonEfforts] {low medium high}
set ::auto_comment::provider pgs
set ::auto_comment::pgsModel "glm-5.3"
set es [::auto_comment::effortSpec pgs]
checkEq "Phoenix Grove's effort control offers the documented scale and says what the field does" \
    [list [dict get $es closed] [dict get $es values] [dict get $es hint]] \
    [list 0 {{model default} none minimal low medium high xhigh max} \
        "Sent as reasoning_effort. model default sends nothing; none turns thinking off where the model supports it, and higher levels ask for more thinking."]
set ::auto_comment::pgsModel "deepseek-v4-flash"
set es [::auto_comment::effortSpec pgs]
check "the model-specific note is appended to the hint" \
    [string match {*Documented for this model: it does not think by default*} [dict get $es hint]] \
    [dict get $es hint]
set ::auto_comment::pgsModel "glm-5.3"
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://example.com"
set ::auto_comment::openaiModel "some-model"
set es [::auto_comment::effortSpec openai]
checkEq "an unknown pair offers three common names with the honest hint" \
    [list [dict get $es closed] [dict get $es values] [dict get $es hint]] \
    [list 0 {{model default} low medium high} \
        "This endpoint does not advertise its reasoning levels; these are common names, not a guaranteed list."]
set ::auto_comment::provider opencode
set ::auto_comment::opencodeModel "some-model"
set es [::auto_comment::effortSpec opencode]
checkEq "opencode offers the common names, not a support list" \
    [dict get $es values] {{model default} low medium high}
set ::auto_comment::provider gemini
set ::auto_comment::model "gemini-3-pro-preview"
set es [::auto_comment::effortSpec gemini]
checkEq "gemini 3 pro is offered LOW and HIGH only" \
    [list [dict get $es closed] [dict get $es values]] \
    [list 1 {{model default} LOW HIGH}]
set ::auto_comment::model "gemini-3.6-flash"
set es [::auto_comment::effortSpec gemini]
checkEq "gemini 3 flash is offered all four levels" \
    [list [dict get $es closed] [dict get $es values]] \
    [list 1 {{model default} MINIMAL LOW MEDIUM HIGH}]
set ::auto_comment::model "gemini-3-unknown"
set es [::auto_comment::effortSpec gemini]
checkEq "an unnamed gemini 3 family gets the conservative pair" \
    [dict get $es values] {{model default} LOW HIGH}
checkEq "gemini 3.x takes a thinking level" \
    [::auto_comment::geminiEffortMode "gemini-3.6-flash"] level
checkEq "gemini 2.5 takes a thinking budget" \
    [::auto_comment::geminiEffortMode "gemini-2.5-flash"] budget
checkEq "an older gemini has no thinking control" \
    [::auto_comment::geminiEffortMode "gemini-2.0-flash"] ""
set ::auto_comment::reasoningEffort "model default"

puts "\n== the native transport: sc_httpPost when the build has it ==\n"

# The C POST runs on a worker thread and starts no process. When it is there the
# request goes through it, and the description the curl argv is built from is
# what it is handed - url, headers, body, timeout - so the two transports send
# one request, not two.
set ::nativeReq {}
proc sc_httpPost {url headers body cb {timeout 180} {idle 0} {progress ""}} {
    set ::nativeReq [list $url $headers $body $cb $timeout $idle $progress]
    return ""
}
set ::savedProvider $::auto_comment::provider
set ::savedUrl $::auto_comment::openaiUrl
set ::savedModel $::auto_comment::openaiModel
set ::savedKey $::auto_comment::openaiKey
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "http://127.0.0.1:11434/v1"
set ::auto_comment::openaiModel "glm-5.3"
set ::auto_comment::openaiKey ""

set ::nativeGot ""
set ::nativeCb {apply {{text} {set ::nativeGot $text}}}
set token [::auto_comment::queryAsync "hello" 0 $::nativeCb]
check "the request went to sc_httpPost, not a curl pipe" \
    [expr {[llength $::nativeReq] == 7 && $token ne ""}] $::nativeReq
checkEq "with the endpoint's url" [lindex $::nativeReq 0] \
    "http://127.0.0.1:11434/v1/chat/completions"
check "with the model the provider configured" \
    [expr {[string first "glm-5.3" [lindex $::nativeReq 2]] > 0}] [lindex $::nativeReq 2]
check "with the JSON content type and nothing else unasked" \
    [expr {[join [lindex $::nativeReq 1] {|}] eq {Content-Type: application/json}}] [lindex $::nativeReq 1]
checkEq "and no ceiling is sent by default (No limit)" [lindex $::nativeReq 4] 0
checkEq "and the idle timeout setting is the timer" [lindex $::nativeReq 5] 300

# The answer lands the way the curl path's did: the body's text for the caller.
set reply [format {{"choices":[{"message":{"content":"%s"}}]}} "the prose"]
{*}[lindex $::nativeReq 3] 200 $reply
checkEq "the model's text reaches the caller" $::nativeGot "the prose"

# A failed request is reported with the endpoint's own message, and a request
# that never got an answer with the transport's reason: the same words the pipe
# path produces, because a user should not be able to tell the transports apart.
set ::nativeGot ""
::auto_comment::queryAsync "hello" 0 $::nativeCb
{*}[lindex $::nativeReq 3] 401 [format {{"error":{"message":"%s"}}} "Missing API key."]
check "a 401 names the endpoint's message" \
    [expr {[string first "Missing API key." $::nativeGot] >= 0}] $::nativeGot
set ::nativeGot ""
::auto_comment::queryAsync "hello" 0 $::nativeCb
{*}[lindex $::nativeReq 3] 0 "curl: (28) Operation timed out after 180012 milliseconds"
check "a transport failure reports its reason" \
    [expr {[string match {ERROR: request failed: curl: (28)*} $::nativeGot]}] $::nativeGot

# The ceiling is the caller's to raise: a whole-game request takes longer than a
# single answer, and the batch path says so.
::auto_comment::queryAsync "hello" 0 $::nativeCb 600
checkEq "a caller's ceiling is the request's" [lindex $::nativeReq 4] 600
checkEq "the idle timeout still rides along" [lindex $::nativeReq 5] 300

# The live view on the native path: sc_httpPost takes a command for each piece
# of the body its worker reads, and the transport turns those pieces into the
# same growing answer the curl pipe reports. Without a view the worker has
# nobody to send them to, so it is handed nothing.
checkEq "a request with no view hands the worker no chunk command" \
    [lindex $::nativeReq 6] ""
set ::nativeLive {}
unset -nocomplain ::nativeGot
set token [::auto_comment::queryAsync "hello" 0 $::nativeCb "" \
    {apply {{text {thinking ""}} {lappend ::nativeLive [list $text $thinking]}}}]
set onChunk [lindex $::nativeReq 6]
check "a request with a view hands the worker a chunk command" \
    [expr {$onChunk ne ""}] $onChunk
# The transport opens the view on the loop before any piece can arrive.
after 5 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
# The worker reports what it read so far, in pieces: here the SSE a reasoning
# model sends, with the thinking first and the answer in two pieces.
proc sse {payload} { return "data: $payload\n" }
# One tick between pieces so each piece is its own progress call: the transport
# coalesces calls closer together than STREAM_TICK.
proc tick {} { after 200 {set ::tick 1}; vwait ::tick; unset -nocomplain ::tick }
{*}$onChunk [sse {{"choices":[{"delta":{"reasoning_content":"mull","content":""}}]}}]
tick
checkEq "the thinking read so far reaches the view in its own field" \
    [lindex $::nativeLive end] [list "" "mull"]
{*}$onChunk [sse {{"choices":[{"delta":{"content":"The knight "}}]}}]
tick
checkEq "then the answer read so far arrives beside it, the thinking kept" \
    [lindex $::nativeLive end] [list "The knight " "mull"]
{*}$onChunk [sse {{"choices":[{"delta":{"content":"goes to f3."}}]}}]
# The worker's own completion carries the whole body; the view's last call is
# the reply the completion callback is handed, not the raw stream.
set reply [format {{"choices":[{"message":{"content":"%s"}}]}} "the prose"]
{*}[lindex $::nativeReq 3] 200 $reply
checkEq "the completion callback gets the reply as before" $::nativeGot "the prose"
checkEq "and the view's last call is that reply" [lindex $::nativeLive end 0] "the prose"
# A piece for a request that is over is dropped, not shown.
set before [llength $::nativeLive]
{*}$onChunk [sse {{"choices":[{"delta":{"content":"too late"}}]}}]
checkEq "a chunk after the reply is dropped" [llength $::nativeLive] $before
# A failed request takes the half answer off the view.
set ::nativeLive {}
::auto_comment::queryAsync "hello" 0 $::nativeCb "" \
    {apply {{text {thinking ""}} {lappend ::nativeLive [list $text $thinking]}}}
{*}[lindex $::nativeReq 6] [sse {{"choices":[{"delta":{"content":"Half an answer"}}]}}]
{*}[lindex $::nativeReq 3] 0 "nothing arrived for 5 minutes"
checkEq "a failed request clears the view" [lindex $::nativeLive end] [list "" ""]
# A chunk boundary can fall inside a line: a partial line is buffered until its
# newline arrives and read once - the live parse is incremental, line by line,
# so a long stream costs its new bytes rather than its whole length per tick.
set ::nativeLive {}
unset -nocomplain ::nativeGot
set token [::auto_comment::queryAsync "hello" 0 $::nativeCb "" \
    {apply {{text {thinking ""}} {lappend ::nativeLive [list $text $thinking]}}}]
set splitChunk [lindex $::nativeReq 6]
after 5 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
set partA "data: \{\"choices\":\[\{\"delta\":\{\"reasoning_content\":\"mu"
set partB "ll\",\"content\":\"\"\}\}\]\}"
{*}$splitChunk $partA
tick
checkEq "a half line is not parsed yet" [lindex $::nativeLive end] [list "" ""]
{*}$splitChunk "$partB\n"
tick
checkEq "the line is read once its newline arrives" [lindex $::nativeLive end] \
    [list "" "mull"]
{*}$splitChunk [sse {{"choices":[{"delta":{"content":"Half "}}]}}]
tick
checkEq "the next line's answer arrives beside the thinking" \
    [lindex $::nativeLive end] [list "Half " "mull"]
{*}$splitChunk [sse {{"choices":[{"delta":{"content":"answer"}}]}}]
tick
checkEq "and the answer accumulates beside it" [lindex $::nativeLive end] \
    [list "Half answer" "mull"]
{*}[lindex $::nativeReq 3] 0 "cancelled"

rename sc_httpPost {}
set ::auto_comment::provider $::savedProvider
set ::auto_comment::openaiUrl $::savedUrl
set ::auto_comment::openaiModel $::savedModel
set ::auto_comment::openaiKey $::savedKey

# ------------------------------------------------- the model list on the event loop --
# The dialog's model list used to be fetched with a blocking exec on the Tk
# thread: an endpoint that drops the SYN froze the settings window for the
# whole --max-time per target. The async fetchers read curl's stdout by
# fileevent, so the loop keeps running while a request is in flight.
puts "\n== the model list fetches on the event loop =="

# The process boundary is the real one: a curl script on PATH that takes as
# long as the test says, like review_transport.tcl.
set fakeCurlDir [file join $tmproot bin]
file mkdir $fakeCurlDir
set fakeCurlLog [file join $tmproot curl.log]
set fh [open [file join $fakeCurlDir curl] w]
fconfigure $fh -encoding utf-8
puts $fh {
#!/bin/sh
printf '%s\n' "$*" >> "$STUB_CURL_LOG"
if [ -n "$STUB_CURL_FAIL_MATCH" ]; then
  case "$*" in
    *"$STUB_CURL_FAIL_MATCH"*) exit 22;;
  esac
fi
sleep "$STUB_CURL_SLEEP"
printf '%s' "$STUB_CURL_BODY"
}
close $fh
file attributes [file join $fakeCurlDir curl] -permissions 0755
set savedPath $::env(PATH)
set ::env(PATH) "$fakeCurlDir:$::env(PATH)"
set ::env(STUB_CURL_LOG) $fakeCurlLog
set ::env(STUB_CURL_FAIL_MATCH) ""
set ::env(STUB_CURL_SLEEP) "0"
set ::env(STUB_CURL_BODY) ""

proc waitAsyncVar {varName ms} {
    upvar #0 $varName var
    set deadline [expr {[clock milliseconds] + $ms}]
    while {![info exists var] && [clock milliseconds] < $deadline} {
        unset -nocomplain ::tick
        after 20 {set ::tick 1}
        vwait ::tick
    }
    unset -nocomplain ::tick
    if {![info exists var]} { return "__timeout__" }
    return $var
}
proc curlLogLines {} {
    if {![file exists $::env(STUB_CURL_LOG)]} { return {} }
    set fh [open $::env(STUB_CURL_LOG) r]
    set data [read $fh]
    close $fh
    set out {}
    foreach line [split $data "\n"] { if {$line ne ""} { lappend out $line } }
    return $out
}

# A slow answer: the call returns while the child is still sleeping and the
# models arrive by callback.
set ::env(STUB_CURL_SLEEP) "1"
set ::env(STUB_CURL_BODY) {{"object":"list","data":[{"id":"model-a"},{"id":"model-b"}]}}
set t0 [clock milliseconds]
unset -nocomplain ::asyncModels
::auto_comment::fetchUrlModelsAsync "https://api.example.com" "" \
    {apply {{models} {set ::asyncModels $models}}}
set elapsed [expr {[clock milliseconds] - $t0}]
check "fetchUrlModelsAsync returns while curl is still running" \
    [expr {$elapsed < 500}] "took ${elapsed} ms against a 1000 ms stub"
check "and the callback has not run inside the call" [expr {![info exists ::asyncModels]}]
checkEq "the models arrive on the event loop" \
    [waitAsyncVar ::asyncModels 8000] {model-a model-b}
check "the async request bounds its connect too" \
    [expr {[string first "--connect-timeout 4" [lindex [curlLogLines] end]] >= 0}] \
    [lindex [curlLogLines] end]

# The first target fails, the native list answers: the same fallback the
# blocking loop does.
set ::env(STUB_CURL_SLEEP) "0"
set ::env(STUB_CURL_FAIL_MATCH) "/v1/models"
set ::env(STUB_CURL_BODY) \
    {{"models":[{"name":"qwen3:8b","capabilities":["completion"]}]}}
unset -nocomplain ::asyncModels
::auto_comment::fetchUrlModelsAsync "https://api.example.com" "" \
    {apply {{models} {set ::asyncModels $models}}}
checkEq "a failed first target falls back to the native list" \
    [waitAsyncVar ::asyncModels 8000] {qwen3:8b}
set ::env(STUB_CURL_FAIL_MATCH) ""

# The local channel: native list first, generic list only when it does not answer.
set ::auto_comment::localUrl "http://localhost:11434"
set ::env(STUB_CURL_BODY) \
    {{"models":[{"name":"glm-5.3","capabilities":["completion"]},{"name":"nomic-embed-text:latest","capabilities":["embedding"]}]}}
unset -nocomplain ::asyncLocal
::auto_comment::localModelListAsync {apply {{res} {set ::asyncLocal $res}}}
checkEq "the local channel's async list filters to chat models" \
    [waitAsyncVar ::asyncLocal 8000] \
    {glm-5.3 http://localhost:11434/api/tags}
set ::env(STUB_CURL_FAIL_MATCH) "api/tags"
set ::env(STUB_CURL_BODY) {{"object":"list","data":[{"id":"qwen3:8b"}]}}
unset -nocomplain ::asyncLocal
::auto_comment::localModelListAsync {apply {{res} {set ::asyncLocal $res}}}
checkEq "a local server without api/tags falls back to the generic list" \
    [waitAsyncVar ::asyncLocal 8000] \
    {qwen3:8b {http://localhost:11434/v1/models http://localhost:11434/api/tags}}
set ::env(STUB_CURL_FAIL_MATCH) ""

# Hosted Ollama, Gemini and DeepSeek answer by callback as well.
set ::auto_comment::ollamaKey "k"
set ::env(STUB_CURL_BODY) \
    {{"models":[{"name":"glm-5.3","capabilities":["completion"]}]}}
unset -nocomplain ::asyncModels
::auto_comment::fetchOllamaModelsAsync {apply {{models} {set ::asyncModels $models}}}
checkEq "the hosted Ollama list answers by callback" \
    [waitAsyncVar ::asyncModels 8000] {glm-5.3}
set ::env(STUB_CURL_BODY) \
    {{"models":[{"name":"models/gemini-3.6-flash"},{"name":"models/embedding-001"}]}}
unset -nocomplain ::asyncModels
::auto_comment::fetchGeminiModelsAsync {apply {{models} {set ::asyncModels $models}}}
checkEq "the Gemini list is filtered to gemini models" \
    [waitAsyncVar ::asyncModels 8000] {gemini-3.6-flash}
set ::env(STUB_CURL_BODY) \
    {{"data":[{"id":"deepseek-v4-pro"},{"id":"deepseek-chat"}]}}
unset -nocomplain ::asyncModels
::auto_comment::fetchDeepSeekModelsAsync {apply {{models} {set ::asyncModels $models}}}
checkEq "the DeepSeek list answers by callback" \
    [waitAsyncVar ::asyncModels 8000] {deepseek-chat deepseek-v4-pro}

# The provider result the dialog applies is the same dict the blocking entry
# point returns: label, targets, models, missing.
set ::auto_comment::openaiUrl "https://api.example.com"
set ::auto_comment::openaiKey ""
set ::env(STUB_CURL_BODY) {{"object":"list","data":[{"id":"model-a"}]}}
unset -nocomplain ::asyncProvider
::auto_comment::providerModelsAsync openai {apply {{res} {set ::asyncProvider $res}}}
set r [waitAsyncVar ::asyncProvider 8000]
checkEq "providerModelsAsync names the source" [dict get $r label] "the endpoint"
checkEq "and carries the models" [dict get $r models] {model-a}
check "and the URLs the failure message would name" \
    [expr {[llength [dict get $r targets]] == 2}] [dict get $r targets]
checkEq "and no missing prerequisite" [dict get $r missing] ""

# ------------------------------------------------- the Ollama effort lookup --
# The Ollama channels ask /api/show what thinking levels a model supports to
# build the effort control. That request runs on the event loop too, and one
# request per (URL, model) serves every dialog rebuild while it is in flight.
puts "\n== the Ollama effort lookup fetches on the event loop =="
proc showLogLines {} {
    set out {}
    foreach line [curlLogLines] {
        if {[string first "/show" $line] >= 0} { lappend out $line }
    }
    return $out
}
set ::auto_comment::thinkingCache [dict create]
set ::auto_comment::thinkingInflight [dict create]
set ::env(STUB_CURL_SLEEP) "1"
set ::env(STUB_CURL_BODY) {{"thinking":{"values":["low","high"],"default":"high"}}}
set t0 [clock milliseconds]
unset -nocomplain ::showAnswer ::showAnswer2
::auto_comment::ollamaThinkingAsync "http://localhost:11434/api" "slow-model" "" \
    {apply {{res} {set ::showAnswer $res}}}
set elapsed [expr {[clock milliseconds] - $t0}]
check "ollamaThinkingAsync returns while curl is still running" \
    [expr {$elapsed < 500}] "took ${elapsed} ms against a 1000 ms stub"
check "and the callback has not run inside the call" [expr {![info exists ::showAnswer]}]
::auto_comment::ollamaThinkingAsync "http://localhost:11434/api" "slow-model" "" \
    {apply {{res} {set ::showAnswer2 $res}}}
checkEq "both callers receive the same answer" \
    [list [dict get [waitAsyncVar ::showAnswer 8000] status] \
          [dict get [waitAsyncVar ::showAnswer2 8000] status]] {ok ok}
checkEq "the thinking values are parsed" [dict get $::showAnswer values] {low high}
checkEq "one request ran for the shared answer" [llength [showLogLines]] 1
set line [lindex [showLogLines] end]
check "the /api/show request bounds its connect" \
    [expr {[string first "--connect-timeout 4" $line] >= 0}] $line
check "and keeps its total limit" [expr {[string first "--max-time 8" $line] >= 0}] $line
check "it posts to the server's /show" \
    [string match "*http://localhost:11434/api/show*" $line] $line
unset -nocomplain ::showAnswer
::auto_comment::ollamaThinkingAsync "http://localhost:11434/api" "slow-model" "" \
    {apply {{res} {set ::showAnswer $res}}}
checkEq "a cached answer is handed over at once" [dict get $::showAnswer status] ok
checkEq "and sends no second request" [llength [showLogLines]] 1
set ::env(STUB_CURL_SLEEP) "0"
set ::env(STUB_CURL_BODY) {{"capabilities":["completion"]}}
unset -nocomplain ::showAnswer
::auto_comment::ollamaThinkingAsync "http://localhost:11434/api" "plain-model" "" \
    {apply {{res} {set ::showAnswer $res}}}
checkEq "a model without thinking metadata answers none" \
    [dict get [waitAsyncVar ::showAnswer 8000] status] none
# A failed fetch must answer error, not none: the free-text fallback depends on
# it, and a non-blocking close alone discarded curl's exit status.
set ::env(STUB_CURL_FAIL_MATCH) "/show"
unset -nocomplain ::showAnswer
::auto_comment::ollamaThinkingAsync "http://localhost:11434/api" "dead-model" "" \
    {apply {{res} {set ::showAnswer $res}}}
checkEq "a failed /api/show answers error, not none" \
    [dict get [waitAsyncVar ::showAnswer 8000] status] error
set ::env(STUB_CURL_FAIL_MATCH) ""

# A request built while the lookup is in flight, or after an answer whose
# levels do not offer the saved effort, carries no think value.
set ::auto_comment::provider local
set ::auto_comment::localUrl "http://localhost:11434"
set ::auto_comment::localModel "pending-model"
set ::auto_comment::reasoningEffort "xhigh"
set ::env(STUB_CURL_SLEEP) "1"
set ::env(STUB_CURL_BODY) {{"thinking":{"values":["low","medium"],"default":"low"}}}
unset -nocomplain ::pendingShow
::auto_comment::ollamaThinkingAsync "http://localhost:11434/api" "pending-model" "" \
    {apply {{res} {set ::pendingShow $res}}}
check "a request built while /api/show is in flight sends no think value" \
    [expr {![string match {*think*} [::auto_comment::chatBody "x" 50]]}] \
    [::auto_comment::chatBody "x" 50]
checkEq "the pending lookup answers the model's levels" \
    [dict get [waitAsyncVar ::pendingShow 8000] values] {low medium}
check "a request built after a cached answer drops an unoffered effort" \
    [expr {![string match {*think*} [::auto_comment::chatBody "x" 50]]}] \
    [::auto_comment::chatBody "x" 50]
set ::auto_comment::reasoningEffort "low"
check "a cached answer keeps an effort the model offers" \
    [string match {*"think":"low"*} [::auto_comment::chatBody "x" 50]] \
    [::auto_comment::chatBody "x" 50]
set ::auto_comment::reasoningEffort "model default"
set ::env(STUB_CURL_SLEEP) "0"

# A dead endpoint: the real curl, no stub. A blackholed address must fail in
# about the connect timeout, not sit through the whole --max-time.
set ::env(PATH) $savedPath
set t0 [clock milliseconds]
unset -nocomplain ::deadModels
::auto_comment::fetchUrlModelsAsync "" "" \
    {apply {{models} {set ::deadModels $models}}} \
    "http://10.255.255.1:18123/v1/models"
set deadResult [waitAsyncVar ::deadModels 9500]
set took [expr {[clock milliseconds] - $t0}]
checkEq "a dead endpoint returns no models" $deadResult {}
check "the connect timeout bounds the dead endpoint" [expr {$took < 9000}] \
    "took ${took} ms; --max-time alone would hold it for 10000"

# The same bound applies to the Ollama /api/show lookup: its --max-time is 8 s,
# so a result well under that shows the connect timeout did the cutting.
set t0 [clock milliseconds]
unset -nocomplain ::deadShow
::auto_comment::ollamaThinkingAsync "http://10.255.255.1:11434/api" "dead-model" "" \
    {apply {{res} {set ::deadShow $res}}}
checkEq "a dead Ollama server answers error" \
    [dict get [waitAsyncVar ::deadShow 9500] status] error
set took [expr {[clock milliseconds] - $t0}]
check "the connect timeout bounds the dead /api/show too" [expr {$took < 6500}] \
    "took ${took} ms; --max-time alone would hold it for 8000"

# ------------------------------------------------------------------- cleanup --
file delete -force $tmproot

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
