#!/usr/bin/env fish

mkdir -p /tmp/copied

function fzfm
    while true
        set selection (ls -a -1 | fzf \
            --multi \
            --height 95% \
            --reverse \
            --info inline-right \
            --prompt "Search: " \
            --border bold \
            --border-label (pwd)"/" \
            --pointer ">" \
            --color=fg:#d0d0d0,fg+:#d0d0d0,bg+:#262626 \
            --color=hl:#5f87af,hl+:#487caf,info:#afaf87,marker:#274a37 \
            --color=pointer:#a62b2b,spinner:#af5fff,prompt:#876253,header:#87afaf \
            \
            --bind "left:accept" \
            --bind "right:accept" \
            --bind "shift-up:preview-up" \
            --bind "shift-down:preview-down" \
            \
            --bind "ctrl-d:execute(bash -e ~/.local/fzfm/create_dir.sh)+reload(ls -a -1)" \
            --bind "ctrl-f:execute(bash -e ~/.local/fzfm/create_file.sh)+reload(ls -a -1)" \
            \
            --bind "ctrl-t:execute(rm -rf {+})+reload(ls -a -1)" \
            \
            --bind "ctrl-c:execute(cp -R {+} /tmp/copied/)" \
            --bind "ctrl-m:execute(mv -n {+} /tmp/copied/)+reload(ls -a -1)" \
            --bind "ctrl-g:execute(sh -c 'mv -n /tmp/copied/* . 2>/dev/null; rm -rf /tmp/copied/*')+reload(ls -a -1)" \
            \
            --bind "esc:execute(rm -rf /tmp/copied/*)+abort" \
            --bind "space:toggle" \
            \
            --preview 'sh -c '"'"'
                file="{}"
                full="$(pwd)/$file"

                echo "Path: $full"
                echo

                if [ -d "$file" ]; then
                    lsd -a --color=always "$file"
                else
                    mime=$(file --mime-type -b "$file")

                    case "$mime" in
                        text/*)
                            bat --style=numbers --color=always "$file" 2>/dev/null
                            ;;
                        image/*)
                            kitten icat --clear --transfer-mode=memory --stdin=no \
                                --place=${FZF_PREVIEW_COLUMNS}x${FZF_PREVIEW_LINES}@0x0 "$file"
                            ;;
                        video/*)
                            echo "Video file"
                            ;;
                        *)
                            file "$file"
                            ;;
                    esac
                fi
            '"'"'')

        # exit if nothing selected
        if test -z "$selection"
            break
        end

        # handle multi-select safely
        set first (string split "\n" "$selection")[1]

        if test -d "$first"
            cd "$first"
        else if test -f "$first"
            set type (string split "/" (file -b --mime-type "$first"))[1]

            switch $type
                case text inode
                    nvim -u ~/.config/nvim/init.lua "$first"

                case image
                    if string match -q "*.xcf" "$first"
                        gimp "$first" 2>/dev/null
                    else
                        sxiv "$first"
                    end

                case video
                    mpv -fs "$first" >/dev/null

                case application
                    if string match -q "*.pdf" "$first"
                        zathura "$first" 2>/dev/null
                    else if string match -q "*.docx" "$first"; or string match -q "*.odt" "$first"
                        devour libreoffice "$first" >/dev/null
                    end
            end
        end
    end
end

clear
fzfm
