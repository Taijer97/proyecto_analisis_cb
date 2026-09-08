import os
import re

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    original_content = content

    # Shimmer colors
    content = content.replace('Color(0xFF243044)', 'Theme.of(context).colorScheme.surfaceContainerHighest')
    content = content.replace('Color(0xFF1E2D42)', 'Theme.of(context).colorScheme.surfaceContainerHigh')
    content = content.replace('Color(0xFF202632)', 'Theme.of(context).colorScheme.surfaceContainerHigh')
    
    # Divider colors
    content = re.sub(r'Colors\.white(10|12|24)(?!\.with)', r'Theme.of(context).dividerColor', content)

    # TextStyle color: Colors.white -> Theme.of(context).colorScheme.onSurface
    # We will use regex to find style: TextStyle(...) and replace color: Colors.white inside it.
    
    # Let's find all TextStyle blocks.
    # A simple approach for multi-line: find "TextStyle(" and then find "color: Colors.white," before the matching closing parenthesis.
    # Since flutter formatting usually puts "color: Colors.white," on its own line or with others, let's just do a regex replace if we see "TextStyle(" nearby or just line-by-line with state.
    
    lines = content.split('\n')
    in_text_style = False
    brace_count = 0
    
    for i, line in enumerate(lines):
        # Update brace count roughly
        if 'TextStyle(' in line:
            in_text_style = True
            
        if in_text_style:
            # Check for color: Colors.white
            if 'color: Colors.white' in line and '.with' not in line and 'Colors.white1' not in line and 'Colors.white2' not in line:
                if 'CircularProgressIndicator' not in line and 'foregroundColor' not in line:
                    # We might be in a gradient button or badge, but if we are strictly in TextStyle, it usually is text.
                    lines[i] = re.sub(r'color:\s*Colors\.white\s*(,|})', r'color: Theme.of(context).colorScheme.onSurface\1', line)
            
            # Simple heuristic for closing TextStyle
            if ')' in line and '(' not in line and line.strip().startswith(')'):
                 in_text_style = False
                 
    content = '\n'.join(lines)
    
    # Remove `const` on lines that now have Theme.of
    lines = content.split('\n')
    for i, line in enumerate(lines):
        if 'Theme.of(context)' in line and 'const ' in line:
            # This is a bit brute force, but removes const from the line
            lines[i] = line.replace('const ', '')
            
    content = '\n'.join(lines)

    if content != original_content:
        # Write back
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"Updated: {filepath}")

def main():
    directory = r'd:\proyectos_2026\sistema_credito_cb\apk_system_cb\lib\features\dashboard\presentation'
    for root, dirs, files in os.walk(directory):
        for file in files:
            if file.endswith('.dart'):
                process_file(os.path.join(root, file))

if __name__ == "__main__":
    main()
