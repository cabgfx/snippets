#!/bin/bash
#
# newapp - Quick Rails app setup with puma-dev
#
# Usage:
#   newapp                    # Current directory, name = folder name
#   newapp myapp              # Current directory, name = "myapp"
#   newapp ~/projects/myapp   # Path ~/projects/myapp, name = "myapp"
#   newapp ../                # Parent directory, name = parent folder name
#
# Installation:
#   Add to ~/.bashrc or ~/.bash_profile:
#     source /path/to/newapp.sh

newapp() {
    # Show help if requested
    if [[ "${1:-}" == "-h" ]] || [[ "${1:-}" == "--help" ]]; then
        cat <<EOF
newapp - Quick Rails app setup with puma-dev

Usage:
  newapp [NAME|PATH]

Arguments:
  NAME    App name (uses current directory)
  PATH    Directory path (extracts name from basename)

Examples:
  newapp                    # Current directory
  newapp myapp              # Name: myapp, Dir: .
  newapp ~/projects/myapp   # Name: myapp, Dir: ~/projects/myapp
  newapp ../                # Name: parent folder, Dir: ..

EOF
        return 0
    fi

    local arg="${1:-}"
    local dir name

    # Determine directory and name based on argument
    if [[ -z "$arg" ]]; then
        # No argument: use current directory
        dir="."
        name="${PWD##*/}"
    elif _newapp_is_path "$arg"; then
        # Argument is a path: resolve it
        dir="$(_newapp_expand_path "$arg")"
        name="$(_newapp_get_name_from_path "$dir")"
    else
        # Argument is a name: use current directory
        dir="."
        name="$arg"
    fi

    # Validate name (basic sanity check)
    if [[ -z "$name" ]] || [[ "$name" == "." ]] || [[ "$name" == ".." ]]; then
        echo "Error: Invalid app name: '$name'" >&2
        return 1
    fi

    # Check required commands
    local missing_cmds=()
    command -v rails >/dev/null 2>&1 || missing_cmds+=("rails")
    command -v puma-dev >/dev/null 2>&1 || missing_cmds+=("puma-dev")

    if [[ ${#missing_cmds[@]} -gt 0 ]]; then
        echo "Error: Missing required commands: ${missing_cmds[*]}" >&2
        return 1
    fi

    # Execute setup commands
    echo "Setting up Rails app: $name in $dir"

    rails new "$dir" -n "$name" || {
        echo "Error: Failed to create Rails app" >&2
        return 1
    }

    puma-dev link -n "$name" "$dir" || {
        echo "Error: Failed to link with puma-dev" >&2
        return 1
    }

    cursor "$dir" || {
        echo "Warning: Failed to open in cursor (continuing...)" >&2
    }

    open "https://${name}.test" || {
        echo "Warning: Failed to open browser (continuing...)" >&2
    }

    echo "✓ Rails app '$name' is ready at https://${name}.test"
}

# Check if argument looks like a path
_newapp_is_path() {
    [[ "$1" == */* ]] || [[ "$1" == ~* ]]
}

# Expand ~ to $HOME (secure, no eval)
_newapp_expand_path() {
    local path="$1"
    if [[ "$path" == ~* ]]; then
        echo "${path/#\~/$HOME}"
    else
        echo "$path"
    fi
}

# Extract app name from path
_newapp_get_name_from_path() {
    local path="$1"
    local clean_path="${path%/}"  # Remove trailing slash

    # Try to resolve path (works for existing dirs and relative paths like "../")
    local resolved
    if resolved="$(cd "$clean_path" 2>/dev/null && pwd)"; then
        # Successfully resolved: use basename of resolved path
        basename "$resolved"
    else
        # Path doesn't exist yet: extract intended name from path
        local name="$(basename "$clean_path")"

        # Handle special relative path cases
        if [[ "$name" == "." ]] || [[ "$name" == ".." ]]; then
            # For "." or "..", resolve parent directory
            local parent="$(dirname "$clean_path")"
            if resolved="$(cd "$parent" 2>/dev/null && pwd)"; then
                basename "$resolved"
            else
                echo "${PWD##*/}"  # Fallback to current directory name
            fi
        else
            echo "$name"
        fi
    fi
}
