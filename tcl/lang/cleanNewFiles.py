import sys
import argparse
import re
import os
import glob

# Language file to language code mapping
LANGUAGE_CODE_MAP = {
    'czech.tcl': 'C',
    'danish.tcl': 'd',
    'deutsch.tcl': 'D',
    'francais.tcl': 'F',
    'greek.tcl': 'G',
    'hungary.tcl': 'H',
    'italian.tcl': 'I',
    'chinese.tcl': 'M',
    'nederlan.tcl': 'N',
    'norsk.tcl': 'O',
    'polish.tcl': 'P',
    'portbr.tcl': 'B',
    'russian.tcl': 'R',
    'serbian.tcl': 'Y',
    'spanish.tcl': 'S',
    'swedish.tcl': 'W',
    'catalan.tcl': 'K',
    'suomi.tcl': 'U',
    'SerbCyr.tcl': 'J',
    'romanian.tcl': 'L',
    'japanese.tcl': 'A',
    'hebrew.tcl': 'V',
    'swahili.tcl': 'Z',
    'hindi.tcl': 'h',
    'ukrainian.tcl': 'Q',
    'bengali.tcl': 'b',
    'turkish.tcl': 'T',
    'korean.tcl': 'k',
    'bulgarian.tcl': 'g',
}

def get_encoding_for_file(filepath):
    """Get the encoding for a language file based on hard-coded lookup table.
    This matches the encoding specified in language.tcl addLanguage commands."""
    import os
    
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
        'chinese.tcl': 'utf-8',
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
        'hebrew.tcl': 'utf-8',   
        'swahili.tcl': 'utf-8',   
        'hindi.tcl': 'utf-8',   
        'ukrainian.tcl': 'utf-8',   
        'bengali.tcl': 'utf-8',   
        'korean.tcl': 'utf-8',   
        'bulgarian.tcl': 'utf-8',   
    }
    
    # Extract base filename from path (handle .new extensions)
    filename = os.path.basename(filepath)
    # Remove .new extension if present
    if filename.endswith('.new'):
        filename = filename[:-4]
    
    # Return encoding from map, default to utf-8 if not found
    return encoding_map.get(filename, 'utf-8')

def read_file_robust(filepath):
    """Reads a file using the hard-coded encoding lookup. Returns (content_lines, used_encoding)."""
    encoding = get_encoding_for_file(filepath)
    try:
        with open(filepath, 'r', encoding=encoding) as f:
            return f.readlines(), encoding
    except UnicodeDecodeError:
        # Fallback to reading with error replacement
        with open(filepath, 'r', encoding=encoding, errors='replace') as f:
            return f.readlines(), f'{encoding}-replace'

def extract_footer(lines):
    """
    Extracts top-level trailing content that lives OUTSIDE the
    proc setLanguage_X {} { ... } block, i.e. a "set tips(<letter>) { ... }"
    Tip of the Day block (and any preceding banner/comment header).

    This content is not part of english.tcl's structure, so the reference
    driven reconstruction in clean_and_reorder() would otherwise silently
    drop it. Returning it here lets us re-append it verbatim.
    Returns a list of raw lines (may be empty).
    """
    tips_idx = None
    for idx, line in enumerate(lines):
        if re.match(r'^\s*set\s+tips\(', line):
            tips_idx = idx
            break
    if tips_idx is None:
        return []

    # Walk back over the contiguous comment/blank header and, if present,
    # start at the banner divider line (######...) so we keep the section
    # header but do NOT swallow the "# end of ...tcl" line that belongs to
    # the reconstructed proc output above it.
    divider_idx = None
    j = tips_idx - 1
    while j >= 0 and (lines[j].strip() == '' or lines[j].lstrip().startswith('#')):
        if re.match(r'^#{6,}', lines[j].strip()):
            divider_idx = j
        j -= 1
    start = divider_idx if divider_idx is not None else tips_idx

    # Collect from start until the tips block's braces are balanced.
    footer = []
    brace = 0
    seen_brace = False
    for k in range(start, len(lines)):
        footer.append(lines[k])
        if k >= tips_idx:
            opens = lines[k].count('{')
            closes = lines[k].count('}')
            brace += opens - closes
            if opens or closes:
                seen_brace = True
            if seen_brace and brace <= 0:
                break
    return footer

def parse_target_file(filepath):
    """
    Parses the target file into a dictionary of {key: lines_list}.
    Handles multi-line translations that span multiple lines.
    Returns: (header_lines, translations, footer_lines, encoding)
    """
    translations = {}
    header_lines = []
    
    cmd_pattern = re.compile(r'^\s*(menuText|translate)\s+\S+\s+(\S+)')
    
    lines, encoding = read_file_robust(filepath)
    footer_lines = extract_footer(lines)
    in_header = True
    
    i = 0
    while i < len(lines):
        line = lines[i]
        
        if in_header:
            if line.strip().startswith('proc setLanguage_'):
                in_header = False
            else:
                header_lines.append(line)
            i += 1
            continue
        
        # Skip TODO markers but process the translation that follows
        if '# ====== TODO To be translated ======' in line:
            i += 1  # Move to next line
            if i < len(lines):
                line = lines[i]  # Get the next line to process
            else:
                break  # End of file
            
        match = cmd_pattern.match(line)
        if match:
            cmd_type = match.group(1)
            tag = match.group(2)
            
            # Collect all lines for this translation (including multi-line continuations)
            translation_lines = [line]
            
            # Check if this line ends with a backslash OR has unbalanced braces
            while i + 1 < len(lines):
                # Count braces to detect multi-line translations
                total_open = sum(l.count('{') for l in translation_lines)
                total_close = sum(l.count('}') for l in translation_lines)
                
                # If braces are balanced and no trailing backslash, we're done
                if total_open == total_close and not translation_lines[-1].rstrip().endswith('\\'):
                    break
                
                i += 1
                translation_lines.append(lines[i])
            
            translations[(cmd_type, tag)] = translation_lines
        
        i += 1

    return header_lines, translations, footer_lines, encoding

ENTRY_RE = re.compile(r'^\s*(menuText|translate)\s+\S+\s+(\S+)')

def check_complete(header, translations, ref_lines):
    """Return why the .new file cannot be cleaned, or None when it can.

    Every menuText/translate key in the reference must have an entry inside
    the target's setLanguage proc, and no entry may sit above that proc: the
    header is copied out verbatim, so an entry there keeps its TODO marker and
    stays outside the proc. Both are signs of a truncated .new file (an
    interrupted machineTranslate run) or of a propagate run that matched
    nothing in the language file.
    """
    in_header = [l for l in header if ENTRY_RE.match(l)]
    if in_header:
        return (f"{len(in_header)} entries sit above 'proc setLanguage_' "
                f"(first: {in_header[0].strip()[:70]})")

    in_proc = False
    missing = []
    for line in ref_lines:
        if not in_proc:
            in_proc = line.strip().startswith('proc setLanguage_')
            continue
        match = ENTRY_RE.match(line)
        if match and (match.group(1), match.group(2)) not in translations:
            missing.append(match.group(2))
    if missing:
        shown = ', '.join(missing[:5]) + (', ...' if len(missing) > 5 else '')
        return f"{len(missing)} keys of the reference have no entry ({shown})"
    return None

def clean_and_reorder(target_file, reference_file, lang_code):
    header, translations, footer, target_encoding = parse_target_file(target_file)
    output_file = target_file + '.clean'
    
    print(f"Reading target file: {target_file}")
    print(f"Target encoding: {target_encoding}")
    print(f"Reading reference file: {reference_file}")
    ref_lines, ref_enc = read_file_robust(reference_file)
    print(f"Reference encoding: {ref_enc}")

    problem = check_complete(header, translations, ref_lines)
    if problem:
        # A .clean written from this file would replace the language file's
        # translations with "# MISSING TRANSLATION" stubs (as happened to
        # czech.tcl on 2026-12-11), so none is written.
        print(f"Refusing to write {output_file}: {problem}")
        if os.path.exists(output_file):
            os.remove(output_file)
        return False

    try:
        # Write using the same encoding as the input target file
        with open(output_file, 'w', encoding=target_encoding) as out:
            
            # Write Header
            for line in header:
                out.write(line)
            
            ref_in_header = True
            cmd_pattern = re.compile(r'^\s*(menuText|translate)\s+\S+\s+(\S+)')
            
            i = 0
            while i < len(ref_lines):
                line = ref_lines[i]
                
                if ref_in_header:
                    if line.strip().startswith('proc setLanguage_'):
                        ref_in_header = False
                        out.write(f"proc setLanguage_{lang_code} {{}} {{\n")
                    i += 1
                    continue
                
                match = cmd_pattern.match(line)
                if match:
                    cmd_type = match.group(1)
                    tag = match.group(2)
                    
                    key = (cmd_type, tag)
                    if key in translations:
                        # Write all lines from the translation (handles multi-line entries)
                        for trans_line in translations[key]:
                            out.write(trans_line)
                    else:
                        out.write(f"# MISSING TRANSLATION for {tag}:\n")
                        out.write(f"# {line}")
                        # Handle multi-line reference entries that are missing
                        ref_lines_collected = [line]
                        while i + 1 < len(ref_lines):
                            # Count braces across all collected lines
                            total_open = sum(l.count('{') for l in ref_lines_collected)
                            total_close = sum(l.count('}') for l in ref_lines_collected)
                            
                            if total_open == total_close and not ref_lines_collected[-1].rstrip().endswith('\\'):
                                break
                            
                            i += 1
                            line = ref_lines[i]
                            ref_lines_collected.append(line)
                            out.write(f"# {line}")
                    
                    # Skip multi-line blocks in reference file
                    # We need to advance 'i' past any continuation lines
                    if key in translations:
                        ref_lines_to_skip = [line]
                        while i + 1 < len(ref_lines):
                            total_open = sum(l.count('{') for l in ref_lines_to_skip)
                            total_close = sum(l.count('}') for l in ref_lines_to_skip)
                            
                            if total_open == total_close and not ref_lines_to_skip[-1].rstrip().endswith('\\'):
                                break
                            
                            i += 1
                            line = ref_lines[i]
                            ref_lines_to_skip.append(line)

                elif '# ====== TODO To be translated ======' in line:
                    # The reference may carry stray TODO markers (e.g. committed
                    # in english.tcl); never copy them into the cleaned output.
                    pass
                else:
                    out.write(line)

                i += 1

            # Re-append any top-level trailing content (e.g. the
            # "set tips(<letter>) { ... }" Tip of the Day block) that lives
            # outside the setLanguage proc. english.tcl has no such block, so
            # the reference-driven reconstruction above never emits it; without
            # this the translated Tips Of The Day would be lost on every run.
            if footer:
                if not footer[0].strip().startswith('#'):
                    out.write("\n")
                else:
                    out.write("\n\n")
                for footer_line in footer:
                    out.write(footer_line)
                if not footer[-1].endswith("\n"):
                    out.write("\n")
                    
        print(f"Successfully cleaned file saved to: {output_file} ({target_encoding})")
        return True
                    
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

def process_all_new_files(reference_file):
    """
    Process all .tcl.new files in the current directory.
    Uses LANGUAGE_CODE_MAP to determine the appropriate language code for each file.
    """
    print("="*70)
    print("Processing all .tcl.new files...")
    print("="*70)
    
    # Find all .tcl.new files in the current directory
    script_dir = os.path.dirname(os.path.abspath(__file__))
    new_files = glob.glob(os.path.join(script_dir, '*.tcl.new'))
    
    if not new_files:
        print("No .tcl.new files found in the directory.")
        return
    
    print(f"\nFound {len(new_files)} .tcl.new file(s)")
    
    processed_files = []
    skipped_files = []
    
    for new_file in sorted(new_files):
        # Extract base filename (remove .new extension)
        base_filename = os.path.basename(new_file)[:-4]  # Remove '.new'
        
        # Look up language code
        lang_code = LANGUAGE_CODE_MAP.get(base_filename)
        
        if not lang_code:
            print(f"\nSkipping {os.path.basename(new_file)}: Unknown language file")
            skipped_files.append(os.path.basename(new_file))
            continue
        
        print(f"\n{'='*70}")
        print(f"Processing: {os.path.basename(new_file)} (Language code: {lang_code})")
        print(f"{'='*70}")
        
        try:
            if clean_and_reorder(new_file, reference_file, lang_code):
                processed_files.append(os.path.basename(new_file))
            else:
                skipped_files.append(os.path.basename(new_file))
        except Exception as e:
            print(f"Error processing {os.path.basename(new_file)}: {e}")
            skipped_files.append(os.path.basename(new_file))
    
    # Summary
    print("\n" + "="*70)
    print("SUMMARY")
    print("="*70)
    print(f"Files processed: {len(processed_files)}")
    
    if processed_files:
        print("\nSuccessfully processed:")
        for fname in processed_files:
            print(f"  {fname} -> {fname}.clean")
    
    if skipped_files:
        print(f"\nSkipped files (no .clean written, see the reasons above): "
              f"{', '.join(skipped_files)}")

    print("\nNote: Check the .new.clean files for cleaned versions.")
    print("="*70)

def main():
    parser = argparse.ArgumentParser(
        description='Clean and reorder translated Tcl files',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  Process a single file:
    python3 cleanNewFiles.py spanish.tcl.new -r english.tcl -c S
  
  Process all .tcl.new files:
    python3 cleanNewFiles.py --all
        """)
    
    parser.add_argument('target_file', nargs='?', help='The translated .new file (not needed with --all)')
    parser.add_argument('-r', '--reference', default='english.tcl', 
                        help='Reference english file for order/structure (default: english.tcl)')
    parser.add_argument('-c', '--code', 
                        help='Language code (e.g. S for Spanish)')
    parser.add_argument('--all', action='store_true',
                        help='Process all .tcl.new files in the directory')
    
    args = parser.parse_args()
    
    if args.all:
        # Process all .tcl.new files
        process_all_new_files(args.reference)
    else:
        # Process single file
        if not args.target_file:
            parser.error('target_file is required when not using --all')
        if not args.code:
            parser.error('-c/--code is required when not using --all')
        
        if not clean_and_reorder(args.target_file, args.reference, args.code):
            sys.exit(1)

if __name__ == '__main__':
    main()
