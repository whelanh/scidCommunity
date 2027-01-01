"""
Translation Script for TODO-marked lines

Format specifiers (%s, %d, %.1f, %%, and the flags/width Tcl accepts) are
protected around the model call: a translation that loses one produces a
format string that raises, or prints the wrong thing, at runtime. A literal
percent sign in prose ("% de victoire", "% games with move to square") is not
a specifier: the space flag is not recognised, so the word after it is
translated whole. If the service drops, reorders or rewrites a token, the
prose between the specifiers is translated in pieces instead, so a placeholder
cannot be lost. Check the guard without a network request with:

    python3 machineTranslate.py --selftest
...
Supported Language Encodings:
==================================================
The script will automatically detect encoding or you can specify it with -e flag:
  utf-8         - English, French, Greek, Italian, Russian, Chinese, Hebrew, Swahili,
                  Japanese, Romanian, Turkish, Hindi, Ukrainian, Bengali
                  Catalan, German, Dutch, Norwegian, Portuguese, Spanish, Finnish, Swedish,
                  Czech, Hungarian, Polish, Korean, Bulgarian, Serbian

Supported Language Codes (use with -l flag):
==================================================
af - Afrikaans          ar - Arabic             az - Azerbaijani
be - Belarusian         bg - Bulgarian          bn - Bengali
bs - Bosnian            ca - Catalan            ceb - Cebuano
co - Corsican           cs - Czech              cy - Welsh
da - Danish             de - German             el - Greek
en - English            eo - Esperanto          es - Spanish
et - Estonian           eu - Basque             fa - Persian
fi - Finnish            fr - French             fy - Frisian
ga - Irish              gd - Scots Gaelic       gl - Galician
gu - Gujarati           ha - Hausa              haw - Hawaiian
he - Hebrew             hi - Hindi              hmn - Hmong
hr - Croatian           ht - Haitian Creole     hu - Hungarian
hy - Armenian           id - Indonesian         ig - Igbo
is - Icelandic          it - Italian            iw - Hebrew
ja - Japanese           jw - Javanese           ka - Georgian
kk - Kazakh             km - Khmer              kn - Kannada
ko - Korean             ku - Kurdish            ky - Kyrgyz
la - Latin              lb - Luxembourgish      lo - Lao
lt - Lithuanian         lv - Latvian            mg - Malagasy
mi - Maori              mk - Macedonian         ml - Malayalam
mn - Mongolian          mr - Marathi            ms - Malay
mt - Maltese            my - Myanmar (Burmese)  ne - Nepali
nl - Dutch              no - Norwegian          ny - Chichewa
or - Odia               pa - Punjabi            pl - Polish
ps - Pashto             pt - Portuguese         ro - Romanian
ru - Russian            sd - Sindhi             si - Sinhala
sk - Slovak             sl - Slovenian          sm - Samoan
sn - Shona              so - Somali             sq - Albanian
sr - Serbian            st - Sesotho            su - Sundanese
sv - Swedish            sw - Swahili            ta - Tamil
te - Telugu             tg - Tajik              th - Thai
tk - Turkmen            tl - Filipino           tr - Turkish
tt - Tatar              ug - Uyghur             uk - Ukrainian
ur - Urdu               uz - Uzbek              vi - Vietnamese
xh - Xhosa              yi - Yiddish            yo - Yoruba
zh-cn - Chinese (Simplified)    zh-tw - Chinese (Traditional)
zu - Zulu

Note: Most common codes are 2 letters, Chinese uses special codes
"""

import sys
import argparse
import re
import time
import os
import json
import shutil
import subprocess
import urllib.parse


class CurlSession:
    """Translate through Google's free endpoint using ``curl``.

    The ``googletrans`` library talks to Google over Python's ``httpx`` stack,
    which Google fingerprint-blocks with HTTP 429 (returning a "Sorry" page)
    while the same request through ``curl`` still succeeds. So this transport
    shells out to ``curl`` and parses the JSON reply directly.

    It keeps the same ``translate(text, src, dest)`` interface the rest of the
    script (``safe_translate`` / ``translate_preserving``) expects.
    """

    USER_AGENT = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'

    def __init__(self):
        self._exe = shutil.which('curl')
        if not self._exe:
            raise RuntimeError(
                'curl not found: install curl to run the machine translation')

    def translate(self, text, src='auto', dest='en'):
        url = ('https://translate.googleapis.com/translate_a/single?'
               + urllib.parse.urlencode({
                   'client': 'gtx',
                   'sl': src,
                   'tl': dest,
                   'dt': 't',
                   'q': text,
               }))
        proc = subprocess.run(
            [self._exe, '-s', '--max-time', '30',
             '-A', self.USER_AGENT, url],
            capture_output=True, text=True)

        if proc.returncode != 0:
            raise RuntimeError(
                'curl failed: {}'.format(proc.stderr.strip()[:200]))

        body = proc.stdout.strip()
        try:
            data = json.loads(body)
        except json.JSONDecodeError:
            # Google's rate-limit / bot page is HTML, not JSON.
            raise RuntimeError(
                'non-JSON reply (rate-limited or blocked): {}'.format(body[:120]))

        if not isinstance(data, list) or not data or not isinstance(data[0], list):
            raise RuntimeError('unexpected reply shape: {}'.format(body[:120]))

        translated = ''.join(seg[0] for seg in data[0] if seg and seg[0])
        if not translated:
            raise RuntimeError('empty translation')
        return translated

    def close(self):
        pass

# Language file to language code mapping
# 'serbian.tcl' is intentionally absent: Google Translate has no Serbian
# written in the Latin alphabet, so it cannot be maintained here.
LANGUAGE_FILE_MAP = {
    'catalan.tcl': 'ca',      # Catalan
    'czech.tcl': 'cs',        # Czech
    'danish.tcl': 'da',       # Danish
    'deutsch.tcl': 'de',      # German
    'francais.tcl': 'fr',     # French
    'greek.tcl': 'el',        # Greek
    'hungary.tcl': 'hu',      # Hungarian
    'italian.tcl': 'it',      # Italian
    'chinese.tcl': 'zh-cn',   # Chinese (Simplified)
    'nederlan.tcl': 'nl',     # Dutch
    'norsk.tcl': 'no',        # Norwegian
    'polish.tcl': 'pl',       # Polish
    'portbr.tcl': 'pt',       # Portuguese (Brazilian)
    'spanish.tcl': 'es',      # Spanish
    'swedish.tcl': 'sv',      # Swedish
    'russian.tcl': 'ru',      # Russian
    'suomi.tcl': 'fi',        # Finnish
    'SerbCyr.tcl': 'sr',      # Serbian Cyrillic
    'romanian.tcl': 'ro',     # Romanian
    'japanese.tcl': 'ja',     # Japanese
    'turkish.tcl': 'tr',      # Turkish
    'hebrew.tcl': 'he',       # Hebrew
    'swahili.tcl': 'sw',      # Swahili
    'hindi.tcl': 'hi',        # Hindi
    'ukrainian.tcl': 'uk',    # Ukrainian
    'bengali.tcl': 'bn',      # Bengali
    'korean.tcl': 'ko',       # Korean
    'bulgarian.tcl': 'bg',    # Bulgarian
}

def get_encoding_for_file(input_file):
    """Get the encoding for a language file based on hard-coded lookup table.
    This matches the encoding specified in language.tcl addLanguage commands."""
    
    # Hard-coded encoding lookup based on language.tcl
    encoding_map = {
        'english.tcl': 'utf-8',
        'catalan.tcl': 'utf-8',
        'czech.tcl': 'utf-8',
        'danish.tcl': 'utf-8',
        'deutsch.tcl': 'utf-8',
        'francais.tcl': 'utf-8',
        'greek.tcl': 'utf-8',
        'hungary.tcl': 'utf-8',
        'italian.tcl': 'utf-8',
        'nederlan.tcl': 'utf-8',
        'norsk.tcl': 'utf-8',
        'polish.tcl': 'utf-8',
        'portbr.tcl': 'utf-8',
        'russian.tcl': 'utf-8',
        'serbian.tcl': 'utf-8',
        'spanish.tcl': 'utf-8',
        'suomi.tcl': 'utf-8',
        'swedish.tcl': 'utf-8',
        'turkish.tcl': 'utf-8',
        'SerbCyr.tcl': 'utf-8',
        'japanese.tcl': 'utf-8',
        'romanian.tcl': 'utf-8',
        'chinese.tcl': 'utf-8', 
        'hebrew.tcl': 'utf-8',
        'swahili.tcl': 'utf-8',
        'hindi.tcl': 'utf-8',
        'ukrainian.tcl': 'utf-8',
        'bengali.tcl': 'utf-8',
        'korean.tcl': 'utf-8',
        'bulgarian.tcl': 'utf-8',
    }
    
    # Extract filename from path
    filename = os.path.basename(input_file)
    
    # Return encoding from map, default to utf-8 if not found
    return encoding_map.get(filename, 'utf-8')

def to_tcl_unicode(text):
    return text

def safe_translate(session, text, src='en', dest='es', max_retries=3):
    """
    Safely translate text with retry logic and error handling.
    Returns the translated text on success, or None on failure.
    """
    if not text or not text.strip():
        return text

    for attempt in range(max_retries):
        try:
            # Add a small delay to avoid rate limiting
            if attempt > 0:
                time.sleep(1 + attempt)

            return session.translate(text, src=src, dest=dest)

        except Exception as e:
            if attempt == max_retries - 1:
                print(f"    Translation failed after {max_retries} attempts: {e}")
                return None
            time.sleep(1)

    return None

# Tcl format specifiers: %s, %d, %.1f, %%, %02d, %u, %b, %x, positional forms,
# and the flags/width/precision Tcl accepts. A translation that loses one of
# these produces a format string that raises (or silently prints the wrong
# thing), so they are protected around the model call. The space flag is left
# out on purpose: "% de victoire" and "% games with move to square" are prose
# with a literal percent sign, not a specifier, and masking their "% d" or
# "% g" would hand the translator a clipped word.
PLACEHOLDER_RE = re.compile(
    r'%(?:%|(?:\d+\$)?[-+0#]*(?:\d+|\*)?(?:\.\d+)?(?:hh|h|ll|l|L)?[bcdiouxXeEfFgGs])'
)
PLACEHOLDER_SPLIT_RE = re.compile('(' + PLACEHOLDER_RE.pattern + ')')
PLACEHOLDER_TOKEN = '[[[PH{}]]]'
PLACEHOLDER_TOKEN_RE = re.compile(r'\[\[\[\s*PH\s*(\d+)\s*\]\]\]', re.IGNORECASE)


def mask_placeholders(text):
    """Return (text with placeholders replaced by tokens, original specifiers)."""
    specs = []

    def replace(match):
        specs.append(match.group(0))
        return PLACEHOLDER_TOKEN.format(len(specs) - 1)

    return PLACEHOLDER_RE.sub(replace, text), specs


def restore_placeholders(text, specs):
    """Put the original specifiers back. None when a token was lost or changed.

    Tokens have to come back in the order they were masked, unless the original
    specifiers are positional (`%2$s`): there the digits choose the argument,
    so a reordering is safe. A reordered non-positional token would feed format
    the wrong argument, so it is treated as a failed translation.
    """
    seen = {}
    order = []
    # Reordering is safe only when every specifier says which argument it
    # takes; a mixed string still feeds the bare ones in order.
    reorder_is_safe = bool(specs) and all(
        re.search(r'\d+\$', spec) for spec in specs)

    def replace(match):
        index = int(match.group(1))
        if index < 0 or index >= len(specs):
            return match.group(0)
        seen[index] = seen.get(index, 0) + 1
        order.append(index)
        return specs[index]

    out = PLACEHOLDER_TOKEN_RE.sub(replace, text)
    if len(seen) != len(specs) or any(count != 1 for count in seen.values()):
        return None
    if not reorder_is_safe and order != sorted(order):
        return None
    if PLACEHOLDER_TOKEN_RE.search(out):
        # An out-of-range token survived; do not leave the marker in the file.
        return None
    return out


# Literal technical identifiers that must survive translation verbatim: the
# Lichess API scope names, the curl executable, and the Lichess brand. Google
# otherwise translates these (curl -> "hair curl", Lichess -> 巫妖, study:read
# -> the local word for "read"), which breaks the token-creation instructions
# and the curl-not-found message.
LITERAL_RE = re.compile(r'\b(study:read|study:write|curl|Lichess)\b')
LITERAL_TOKEN = '[[[LT{}]]]'
LITERAL_TOKEN_RE = re.compile(r'\[\[\[\s*LT\s*(\d+)\s*\]\]\]', re.IGNORECASE)


def mask_literals(text):
    """Return (text with literal identifiers replaced by tokens, originals)."""
    terms = []

    def replace(match):
        terms.append(match.group(0))
        return LITERAL_TOKEN.format(len(terms) - 1)

    return LITERAL_RE.sub(replace, text), terms


def restore_literals(text, terms):
    """Put the literal identifiers back. None when one was lost or changed."""
    seen = set()

    def replace(match):
        index = int(match.group(1))
        if index < 0 or index >= len(terms):
            return match.group(0)
        seen.add(index)
        return terms[index]

    out = LITERAL_TOKEN_RE.sub(replace, text)
    if len(seen) != len(terms) or LITERAL_TOKEN_RE.search(out):
        return None
    return out


def translate_segments(session, text, src, dest):
    """Translate the prose between placeholders and join the originals back in.

    This is the fallback when the service drops or rewrites a token. It costs
    one request per segment, but a placeholder cannot be lost. The pieces keep
    their original leading and trailing whitespace: the service returns the
    translated core trimmed, and gluing trimmed pieces to a specifier would
    close up the spaces around it.
    """
    parts = PLACEHOLDER_SPLIT_RE.split(text)
    out = []
    for index, part in enumerate(parts):
        if index % 2:
            out.append(part)
            continue
        core = part.strip()
        if not core:
            out.append(part)
            continue
        lead = part[:len(part) - len(part.lstrip())]
        trail = part[len(part.rstrip()):]
        translated = safe_translate(session, core, src=src, dest=dest)
        if translated is None:
            return None
        out.append(lead + translated.strip() + trail)
    return ''.join(out)


def translate_preserving(session, text, src='en', dest='es'):
    """Translate one entry without losing its format specifiers or literal terms.

    The whole string is translated once with tokens in place, which keeps the
    grammar around the placeholders and technical identifiers. If a token does
    not come back exactly once, the text between the placeholders is translated
    in pieces instead.
    """
    if not text or not text.strip():
        return text
    lit_masked, terms = mask_literals(text)
    masked, specs = mask_placeholders(lit_masked)
    if not specs and not terms:
        return safe_translate(session, text, src=src, dest=dest)
    translated = safe_translate(session, masked, src=src, dest=dest)
    if translated is not None:
        restored = restore_placeholders(translated, specs)
        if restored is not None:
            restored = restore_literals(restored, terms)
            if restored is not None:
                return restored
    return translate_segments(session, text, src=src, dest=dest)


def selftest():
    """Check the guard without a network call: identity, loss, order, spacing."""
    class Identity:
        def translate(self, text, src='auto', dest='en'):
            return text

    class DropsTokens(Identity):
        def translate(self, text, src='auto', dest='en'):
            return re.sub(r'\[\[\[\s*PH\s*\d+\s*\]\]\]', '', text)

    class TrimsAndDrops(DropsTokens):
        def translate(self, text, src='auto', dest='en'):
            return super().translate(text, src=src, dest=dest).strip()

    class SwapsFirstTwo(Identity):
        def translate(self, text, src='auto', dest='en'):
            return re.sub(r'\[\[\[PH0\]\]\](.*?)\[\[\[PH1\]\]\]',
                          r'[[[PH1]]]\1[[[PH0]]]', text, flags=re.S)

    cases = [
        'Engine window %s',
        'game %s of %s',
        'Reviewing position %s of %s',
        '%s: %s%% accuracy, ACPL %d, estimated Elo %d',
        '100%% done',
        '%02d items',
        'no placeholders',
    ]
    # A literal percent sign in prose is not a specifier: masking "% d" in
    # "% de victoire" or "% g" in "% games" would translate a clipped word.
    prose = [
        '50% off',
        '100% done',
        '% de victoire',
        '% games with move to square',
    ]
    failures = 0

    for text in prose:
        _, specs = mask_placeholders(text)
        if specs:
            print(f"FAIL prose masked as specifiers: {text!r} -> {specs!r}")
            failures += 1

    for session in (Identity(), DropsTokens(), TrimsAndDrops(), SwapsFirstTwo()):
        for text in cases:
            got = translate_preserving(session, text)
            want = PLACEHOLDER_RE.findall(text)
            have = PLACEHOLDER_RE.findall(got) if got else []
            if got is None or have != want:
                print(f"FAIL {type(session).__name__}: {text!r} -> {got!r}")
                failures += 1

    # Whitespace around a specifier, through the piecewise fallback.
    spaced = 'game %s of %s'
    got = translate_preserving(TrimsAndDrops(), spaced)
    if got != spaced:
        print(f"FAIL spacing in fallback: {spaced!r} -> {got!r}")
        failures += 1

    # A reordered non-positional token would feed format the wrong argument;
    # the positional form is allowed to reorder.
    got = translate_preserving(SwapsFirstTwo(), 'game %s of %s')
    if got != 'game %s of %s':
        print(f"FAIL reordered specifiers: 'game %s of %s' -> {got!r}")
        failures += 1
    got = translate_preserving(Identity(), 'game %2$s of %1$s')
    if got != 'game %2$s of %1$s':
        print(f"FAIL positional specifiers: 'game %2$s of %1$s' -> {got!r}")
        failures += 1

    # Literal identifiers (curl, Lichess, study:read/write) must survive.
    literals = [
        'curl not found',
        'scopes study:read and study:write',
        'Publish to Lichess study',
    ]
    for text in literals:
        got = translate_preserving(Identity(), text)
        if got != text:
            print(f"FAIL literal identity: {text!r} -> {got!r}")
            failures += 1
        masked, terms = mask_literals(text)
        if restore_literals(masked, terms) != text:
            print(f"FAIL literal round-trip: {text!r}")
            failures += 1

    if failures:
        print(f"{failures} placeholder guard failures")
        return 1
    print(f"placeholder guard: {len(cases) * 4 + len(prose) + 3 + 2 * len(literals)} cases ok")
    return 0


def process_all_files(script_dir):
    """
    Process all language files in the current directory.
    Uses the LANGUAGE_FILE_MAP to determine the appropriate language code for each file.
    """
    print("="*70)
    print("Processing all language files...")
    print("="*70)
    
    total_files = 0
    total_translations = 0
    skipped_files = []
    processed_files = []
    
    for filename, lang_code in sorted(LANGUAGE_FILE_MAP.items()):
        file_path = os.path.join(script_dir, filename)
        
        if not os.path.exists(file_path):
            print(f"\nSkipping {filename}: File not found")
            skipped_files.append(filename)
            continue
        
        print(f"\n{'='*70}")
        print(f"Processing: {filename} -> Language: {lang_code}")
        print(f"{'='*70}")
        
        try:
            # Get encoding for this file
            encoding = get_encoding_for_file(file_path)
            
            # Process the file
            result = process_file(file_path, lang_code, encoding, return_stats=True)
            
            if result:
                total_files += 1
                total_translations += result.get('translation_count', 0)
                processed_files.append((filename, result.get('translation_count', 0)))
        
        except Exception as e:
            print(f"\nError processing {filename}: {e}")
            skipped_files.append(filename)
    
    # Summary
    print("\n" + "="*70)
    print("SUMMARY")
    print("="*70)
    print(f"Files processed: {total_files}")
    print(f"Total translations: {total_translations}")
    
    if processed_files:
        print("\nFiles with translations:")
        for fname, count in processed_files:
            if count > 0:
                print(f"  {fname}: {count} translations")
    
    if skipped_files:
        print(f"\nSkipped files: {', '.join(skipped_files)}")
    
    print("\nNote: Check the .new files for each language file.")
    print("="*70)

TODO_MARKER = '# ====== TODO To be translated ======'
ENTRY_RE = re.compile(r'^\s*(menuText|translate|helpMsg)\s+(\S+)\s+(\S+)')


def collect_entry(lines, start):
    """Return the lines of the entry at start, continuation lines included."""
    entry = [lines[start]]
    brace_count = lines[start].count('{') - lines[start].count('}')
    j = start + 1
    while ((brace_count > 0 or entry[-1].rstrip().endswith('\\'))
           and j < len(lines)):
        entry.append(lines[j])
        brace_count += lines[j].count('{') - lines[j].count('}')
        j += 1
    return entry


def load_english_entries(input_file):
    """Return {(command, tag): entry lines} from the english.tcl beside input_file.

    Empty when there is no english.tcl there; already_translated() then
    reports nothing and every marked entry is translated.
    """
    path = os.path.join(os.path.dirname(os.path.abspath(input_file)), 'english.tcl')
    if not os.path.exists(path):
        return {}
    with open(path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    entries = {}
    i = 0
    while i < len(lines):
        match = ENTRY_RE.match(lines[i])
        if match and match.group(2) == 'E':
            entry = collect_entry(lines, i)
            entries[(match.group(1), match.group(3))] = entry
            i += len(entry)
        else:
            i += 1
    return entries


def already_translated(entry_lines, english):
    """True when a marked entry no longer holds the text of english.tcl.

    propagatelang.tcl copies the English entry under its marker, so a marked
    entry with other text has a marker that belonged to an entry since removed.
    Sending it as English would damage the translation that is there.
    """
    match = ENTRY_RE.match(entry_lines[0])
    if not match:
        return False
    source = english.get((match.group(1), match.group(3)))
    if source is None:
        return False
    # The same substitution propagatelang.tcl makes on every line it copies.
    code = f' {match.group(2)} '
    return ([l.replace(' E ', code, 1).strip() for l in source]
            != [l.strip() for l in entry_lines])


def process_file(input_file, target_language, encoding, return_stats=False):
    session = CurlSession()
    output_file = input_file + '.new'

    if encoding is None:
        encoding = get_encoding_for_file(input_file)
        print(f"Using encoding: {encoding}")

    try:
        with open(input_file, 'r', encoding=encoding, errors='replace') as infile:
            lines = infile.readlines()
        english = load_english_entries(input_file)

        with open(output_file, 'w', encoding=encoding, errors='replace') as outfile:
            
            i = 0
            translation_count = 0
            
            while i < len(lines):
                line = lines[i]

                if TODO_MARKER in line and i + 1 < len(lines):
                    # Drop a marker left behind by a removed entry: one that is
                    # followed by another marker, or by a translated entry.
                    if TODO_MARKER in lines[i+1]:
                        print(f"Dropping stray TODO marker on line {i+1}.")
                        i += 1
                        continue
                    if already_translated(collect_entry(lines, i + 1), english):
                        print(f"Dropping stray TODO marker on line {i+1}: the entry is "
                              f"not the English text, keeping it as it is.")
                        print(f"  Content: {lines[i+1].strip()}")
                        i += 1
                        continue

                outfile.write(line)
                
                if TODO_MARKER in line:
                    if i + 1 < len(lines):
                        # Collect all lines for this entry (handle multi-line)
                        entry_lines = collect_entry(lines, i + 1)
                        
                        # Join all lines for analysis
                        full_entry = ''.join(entry_lines)
                        first_line = entry_lines[0]
                        
                        translated_lines = None
                        
                        # Regex 1: menuText with text in quotes AND braces (The full format)
                        match_full = re.search(r'^(menuText\s+.*?)"(.*?)"(.*?)\{(.*)\}(\s*)$', full_entry, re.DOTALL)
                        
                        # Regex 2: menuText with JUST quotes
                        match_quotes = re.search(r'^(menuText\s+.*?)"(.*?)"(.*?)$', first_line)
                        
                        # Regex 3: translate command with braces (single or multi-line)
                        match_trans_braces = re.search(r'^(translate\s+.*?)\{(.*)\}(\s*)$', full_entry, re.DOTALL)
                        
                        # Regex 4: translate command with quotes
                        match_trans_quotes = re.search(r'^(translate\s+.*?)"(.*)"(\s*)$', first_line)

                        if match_full:
                            print(f"Translating Line {i+2} (menuText full, {len(entry_lines)} lines)...")
                            text1_tr = translate_preserving(session, match_full.group(2), src='en', dest=target_language)
                            text2_tr = translate_preserving(session, match_full.group(4), src='en', dest=target_language)
                            if text1_tr is not None and text2_tr is not None:
                                translated_lines = f'{match_full.group(1)}"{text1_tr}"{match_full.group(3)}{{{text2_tr}}}{match_full.group(5)}'

                        elif match_quotes:
                            print(f"Translating Line {i+2} (menuText quotes)...")
                            text1_tr = translate_preserving(session, match_quotes.group(2), src='en', dest=target_language)
                            if text1_tr is not None:
                                translated_lines = f'{match_quotes.group(1)}"{text1_tr}"{match_quotes.group(3)}\n'

                        elif match_trans_braces:
                            print(f"Translating Line {i+2} (translate braces, {len(entry_lines)} lines)...")
                            text_tr = translate_preserving(session, match_trans_braces.group(2), src='en', dest=target_language)
                            if text_tr is not None:
                                translated_lines = f'{match_trans_braces.group(1)}{{{text_tr}}}{match_trans_braces.group(3)}'

                        elif match_trans_quotes:
                            print(f"Translating Line {i+2} (translate quotes)...")
                            text_tr = translate_preserving(session, match_trans_quotes.group(2), src='en', dest=target_language)
                            if text_tr is not None:
                                translated_lines = f'{match_trans_quotes.group(1)}"{text_tr}"{match_trans_quotes.group(3)}\n'

                        if translated_lines:
                            outfile.write(translated_lines)
                            translation_count += 1
                            i += len(entry_lines)  # Skip all the lines we've processed
                        else:
                            if match_full or match_quotes or match_trans_braces or match_trans_quotes:
                                print(f"Warning: Translation failed for line {i+2}, preserving TODO marker.")
                            else:
                                print(f"Warning: Line {i+2} follows TODO but doesn't match any expected format.")
                                print(f"  Content: {first_line.strip()}")
                
                i += 1

        print(f"\n{'='*50}")
        print(f"Translation complete!")
        print(f"Lines translated: {translation_count}")
        print(f"Output saved to: {output_file}")
        
        if return_stats:
            return {
                'translation_count': translation_count,
                'output_file': output_file
            }
        
    except FileNotFoundError:
        print(f"Error: File '{input_file}' not found")
        if return_stats:
            return None
        sys.exit(1)
    except Exception as e:
        print(f"Error processing file: {e}")
        import traceback
        traceback.print_exc()
        if return_stats:
            return None
        sys.exit(1)
    finally:
        session.close()

def main():
    # Translate all TODO comments in spanish.tcl to Spanish
    #     python3 machineTranslate.py spanish.tcl -l es
    # Or explicitly specify encoding (though auto-detection works)
    #     python3 machineTranslate.py spanish.tcl -l es -e utf-8
    # Process all language files
    #     python3 machineTranslate.py --all
    parser = argparse.ArgumentParser(
        description='Translate TODO-marked lines in language files',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  Process a single file:
    python3 machineTranslate.py spanish.tcl -l es
  
  Process all language files:
    python3 machineTranslate.py --all

  Check the placeholder guard offline:
    python3 machineTranslate.py --selftest
        """)
    
    parser.add_argument('filename', nargs='?', help='Input file to process (not needed with --all)')
    parser.add_argument('-l', '--language', default='es',
                       help='Target language code (default: es for Spanish)')
    parser.add_argument('-e', '--encoding', default=None,
                       help='File encoding to force')
    parser.add_argument('--all', action='store_true',
                       help='Process all language files in the current directory')
    parser.add_argument('--selftest', action='store_true',
                       help='Check the placeholder guard without a network call')

    args = parser.parse_args()

    if args.selftest:
        sys.exit(selftest())

    print("translation transport: curl")

    if args.all:
        # Process all language files
        script_dir = os.path.dirname(os.path.abspath(__file__))
        process_all_files(script_dir)
    else:
        # Process single file
        if not args.filename:
            parser.error('filename is required when not using --all')
        
        print(f"Processing file: {args.filename}")
        print(f"Target language: {args.language}")
        print("-" * 50)

        process_file(args.filename, args.language, args.encoding)

if __name__ == '__main__':
    main()