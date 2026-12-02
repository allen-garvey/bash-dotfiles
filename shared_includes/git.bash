#Shared includes for git

#function to create git repository and default .gitignore
function git_setup() { 
	local git_setup_dir="${DOTFILES_DIR}git/";
	local current_year=$(date -u "+%Y");
	
	git init;
	cat "${git_setup_dir}default.gitignore" >> .gitignore;
	sed "s/@CURRENT_YEAR/$current_year/" "${git_setup_dir}default_license.txt" >> license.txt; 
	cat "${git_setup_dir}default_readme.md" >> README.md;
	cat "${git_setup_dir}.prettierrc.json" >> .prettierrc.json;
}

#alias to add all to git and check
alias ga="git add .; git status;"

alias gm="git commit -m"

alias gu="git pull"

function gum() {
	git show-branch main 2> /dev/null;
	if [ $? -eq 0 ]; then
        git checkout main;
    else
    	git checkout master;
    fi
    
    if [ $? -eq 0 ]; then
        git pull;
    fi
}

function gumr() {
	local current_branch_name="$(git rev-parse --abbrev-ref HEAD)"
	gum
	git checkout "$current_branch_name"
}

alias gts="git status"

alias gitl="git log"

#function to copy git repo and gitignore
function git_copy() { 
	if [[ -z $1 ]]; then
		>&2 echo "usage: ${FUNCNAME[0]} destination_directory"
		return 1;
	fi

	cp -r "./.git" "$1/.git"; 
	cp "./.gitignore" "$1/.gitignore"; 
}

function git_merge() {
	if [[ -z $1 ]]; then
		>&2 echo "usage: ${FUNCNAME[0]} git_branch_to_merge"
		return 1;
	fi

	git merge $1 --no-edit;
}

#show diff between staged files and HEAD
#hide whitespace differences flag from little things i like to do with git
#https://csswizardry.com/2017/05/little-things-i-like-to-do-with-git/
alias git_diff="git diff --cached -w --word-diff"

#alias to discard all uncommited changes
alias git_discard="git checkout -- ."

# revert previous commit
# and move changes to staging
function git_revert(){
	git reset --soft HEAD^;
	git status;
}

#branching aliases
alias gg="git for-each-ref --format=' %(authorname) %09 %(refname:lstrip=2)' --sort=committerdate --sort=authorname"
alias ggg="git show-branch;"

function gitc() { git checkout -b $1; }

alias gitc-="git checkout -"

#pushes current branch
function gp(){
	local current_branch_name="$(git rev-parse --abbrev-ref HEAD)"
	if [[ -z "$current_branch_name" ]]; then
		>&2 echo "You do not appear to be currently in a git branch"
		return 1;
	fi

	local git_push_remote="${1:-origin}"

	echo "git push $git_push_remote $current_branch_name"
	git push "$git_push_remote" "$current_branch_name"
}

# force push current branch
function git_force_push(){
	local current_branch_name="$(git rev-parse --abbrev-ref HEAD)"

	if [[ -z "$current_branch_name" ]]; then
		>&2 echo "You do not appear to be currently in a git branch"
		return 1;
	fi

	if [[ "$current_branch_name" == 'master' ]] || [[ "$current_branch_name" == 'main' ]]; then
		>&2 echo "Sorry Dave, I can't let you force push to $current_branch_name"
		return 1;
	fi

	read -p "Are you sure you want to 'git push origin ${current_branch_name} --force'? (y/n) " -r
	echo    # (optional) move to a new line
	if [[ $REPLY =~ ^[Yy]$ ]]
	then
		git push origin "${current_branch_name}" --force
	fi
}

# interactive prompt to stage files
function git_stage(){
	while true
	do
		local staged_files=$(git status --porcelain | grep '^. ' | awk '{ print $NF }')
		local unstaged_files=$(git status --porcelain | grep '^.[^ ]' | awk '{ print $NF }')
		
		# test for no files to stage
		if [[ -z "$unstaged_files" && -z "$staged_files" ]]; then
			echo "No files to stage"
			break;
		fi
		
		echo -e "** Git staged files **\n"
		if [[ -n "$staged_files" ]]; then
			echo "$staged_files" | awk '{ print NR")", "\033[32m"$NF"\033[0m" }'
		fi

		echo -e "\n** Unstaged files **\n"
		if [[ -n "$unstaged_files" ]]; then
			echo "$unstaged_files" | awk '{ print NR")", $NF }'
		fi
		echo ""

		read -r -p "Enter file number to stage or u and file number to unstage: " file_number

		if [[ "$file_number" == "uall" ]]; then
			git restore --staged .
			continue;

		elif [[ "$file_number" == "all" ]]; then
			git add .
			continue;

		elif ! [[ "$file_number" =~ ^u?[0-9]+$ ]]; then
			echo "Exiting..."
			break;
		fi

		if [[ "$file_number" =~ ^u ]]; then
			# unstage by file number
			file_number=$(echo "$file_number" | sed -E 's/^u//')
			file_name=$(echo "$staged_files" | awk -v file_number="$file_number" 'NR==file_number {print $NF}')

			if [[ -n "$file_name" ]]; then
				git restore --staged "$file_name"
			fi		
		else
			# stage by file number
			file_name=$(echo "$unstaged_files" | awk -v file_number="$file_number" 'NR==file_number {print $NF}')

			if ! [[ -z "$file_name" ]]; then
				git add "$file_name"
			fi
		fi
	done

	git status
}
