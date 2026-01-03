nvm() {
 local session_name="${1:-dev}"
  
  # Create new session with first window
  tmux new-session -d -s "$session_name" -x 200 -y 50
  
  # Split the window horizontally (70/30 split)
  tmux split-window -v -t "$session_name" -p 20
  
  # Run nvim in the upper (left) pane
  tmux send-keys -t "$session_name:0.0" "nvim ." Enter
  
  # Create a new window
  tmux new-window -t "$session_name"
  
  # Attach to the session
  tmux attach-session -t "$session_name"
}
