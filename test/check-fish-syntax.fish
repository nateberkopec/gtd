#!/usr/bin/env fish

set candidates bin/* tools/* tools/*/* test/*.fish
set fish_files

for file in $candidates
    if not test -f "$file"
        continue
    end

    set shebang (head -n 1 "$file")
    if string match -q '#!/usr/bin/env fish' -- "$shebang"
        set -a fish_files "$file"
    end
end

if test (count $fish_files) -eq 0
    echo "No fish scripts found"
    exit 1
end

set failures 0
for file in $fish_files
    fish --no-execute "$file" >/dev/null 2>&1
    if test $status -ne 0
        if type -q gum
            gum style --foreground 1 "✗ fish syntax error: $file"
        else
            echo "✗ fish syntax error: $file"
        end
        fish --no-execute "$file"
        set failures (math $failures + 1)
    end
end

if test $failures -gt 0
    if type -q gum
        gum style --foreground 1 "Fish syntax check failed."
    else
        echo "Fish syntax check failed."
    end
    exit 1
end

if type -q gum
    gum style --foreground 2 "Fish syntax check OK."
else
    echo "Fish syntax check OK."
end
