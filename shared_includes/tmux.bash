function tmux_4(){
    # based on: https://superuser.com/questions/440015/restore-tmux-session-after-reboot and https://stackoverflow.com/questions/59327704/tmux-open-4-panes-and-set-each-of-those-panes-to-a-specific-directory

    if [[ -z $1 ]]; then
		>&2 echo "usage: ${FUNCNAME[0]} session_name"
		return 1;
	fi

    local SESSIONNAME=$1
    tmux has-session -t $SESSIONNAME &> /dev/null

    if [[ $? != 0 ]]; then
        tmux new-session -s $SESSIONNAME -n main -d
        tmux split-window -h
        tmux split-window -v
        tmux select-pane -t 0
        tmux split-window -v
        tmux select-pane -t 0
    fi

    tmux attach -t $SESSIONNAME
}

function tmux_2(){
    if [[ -z $1 ]]; then
		>&2 echo "usage: ${FUNCNAME[0]} session_name"
		return 1;
	fi

    local SESSIONNAME=$1
    tmux has-session -t $SESSIONNAME &> /dev/null

    if [[ $? != 0 ]]; then
        tmux new-session -s $SESSIONNAME -n main -d
        tmux split-window -h
        tmux select-pane -t 0
    fi

    tmux attach -t $SESSIONNAME
}