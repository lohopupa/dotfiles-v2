#
# [[ -z "$NOTES_PATH" ]] && NOTES_PATH=~/.notes.log
#
#
# note(){
#     echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$NOTES_PATH"
# }
#
# notes() {
#     [[ ! -f "$NOTES_PATH" ]] && echo "No notes yet." && return
#     cat "$NOTES_PATH"
# }
