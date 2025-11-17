# newapp

A bash function for quickly setting up new Rails applications with puma-dev.

## Installation

Add to your `~/.bashrc` or `~/.bash_profile`:

```bash
source /path/to/newapp.sh
```

## Usage

```bash
newapp                    # Current directory, name = folder name
newapp myapp              # Current directory, name = "myapp"
newapp ~/projects/myapp   # Path ~/projects/myapp, name = "myapp"
newapp ../                # Parent directory, name = parent folder name
```

## Requirements

- Ruby on Rails
- puma-dev
- cursor (optional, for opening the project)
- macOS `open` command (optional, for opening browser)

## How it works

1. Creates a new Rails application with `rails new`
2. Links the app with puma-dev
3. Opens the project in cursor (if available)
4. Opens the app in your browser at `https://<name>.test`

The function automatically determines whether the argument is a path or a name. Paths are resolved and their basename is used as the app name.

## License

MIT

## Author

Casper Klenz-Kitenge ([@cabgfx](https://github.com/cabgfx))

---

## About this code

This code was created with assistance from an AI coding assistant (via Cursor). The implementation, structure, and design decisions were developed through collaborative interaction between the author and the AI system. All code is provided as-is under the MIT license.

