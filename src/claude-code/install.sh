#!/bin/bash
# Differs from the official feature: bash instead of sh, as the other features of this repository, so that a BASH_ENV hook applies to it.
set -eu

# Function to detect the package manager and OS type
detect_package_manager() {
    for pm in apt-get apk dnf yum; do
        if command -v $pm >/dev/null; then
            case $pm in
                apt-get) echo "apt" ;;
                *) echo "$pm" ;;
            esac
            return 0
        fi
    done
    echo "unknown"
    return 1
}

# Function to install packages using the appropriate package manager
install_packages() {
    local pkg_manager="$1"
    shift
    local packages="$@"
    
    case "$pkg_manager" in
        apt)
            apt-get update
            apt-get install -y $packages
            ;;
        apk)
            apk add --no-cache $packages
            ;;
        dnf|yum)
            $pkg_manager install -y $packages
            ;;
        *)
            echo "WARNING: Unsupported package manager. Cannot install packages: $packages"
            return 1
            ;;
    esac
    
    return 0
}

# Map of package manager to required firewall packages
get_firewall_packages() {
    local pkg_manager="$1"
    
    case "$pkg_manager" in
        apt) echo "iptables ipset dnsutils jq curl aggregate" ;;
        # No 'aggregate' on Alpine (see init-firewall.sh)
        apk) echo "iptables ipset bind-tools jq curl" ;;
        dnf|yum) echo "iptables ipset bind-utils jq curl aggregate" ;;
        *) echo "" ;;
    esac
}

# Function to install firewall packages
install_firewall_packages() {
    local pkg_manager="$1"
    local packages=$(get_firewall_packages "$pkg_manager")
    
    if [ -z "$packages" ]; then
        echo "WARNING: Could not determine firewall packages for this system type"
        return 1
    fi
    
    echo "Installing firewall packages: $packages"
    install_packages "$pkg_manager" $packages
}

# Function to set up firewall script
setup_firewall_script() {
    local script_path="/usr/local/bin/init-firewall.sh"
    
    echo "Setting up firewall initialization script..."
    
    # Create destination directory and copy the script
    mkdir -p /usr/local/bin
    cp "$(dirname "$0")/init-firewall.sh" "$script_path"
    chmod +x "$script_path"
    
    cat <<EOF

Optional network firewall script installed at $script_path

To enable the firewall, add these to your devcontainer.json:

  "runArgs": [
    "--cap-add=NET_ADMIN",
    "--cap-add=NET_RAW"
  ],
  "postCreateCommand": "sudo $script_path"

The firewall restricts outbound connections to only essential services
like GitHub, npm registry, and the Anthropic API.

EOF
}

# Function to install Claude Code CLI
install_claude_code() {
    echo "Installing Claude Code CLI..."
    npm install -g @anthropic-ai/claude-code

    if command -v claude >/dev/null; then
        echo "Claude Code CLI installed successfully!"
        claude --version
        return 0
    else
        echo "ERROR: Claude Code CLI installation failed!"
        return 1
    fi
}

# Main script starts here
main() {
    echo "Activating feature 'claude-code'"

    # Detect package manager
    PKG_MANAGER=$(detect_package_manager)
    echo "Detected package manager: $PKG_MANAGER"

    # Install firewall packages (always install but don't activate)
    echo "Installing optional firewall packages..."
    install_firewall_packages "$PKG_MANAGER" || echo "Firewall package installation failed, but continuing..."

    # Node.js and npm come from the 'node' feature of this repository, declared in 'dependsOn' in
    # devcontainer-feature.json: it is always installed first (Debian, Ubuntu and Alpine included).
    # The official feature installed Node.js itself when it was missing; that code has been removed.
    if ! command -v node >/dev/null || ! command -v npm >/dev/null; then
        echo "ERROR: Node.js and npm are required, but the 'node' feature (ghcr.io/Cleler/devcontainer-features/node) didn't provide them."
        exit 1
    fi

    # Install Claude Code CLI
    install_claude_code || exit 1

    # Always set up the firewall script, but don't execute it
    setup_firewall_script
}

# Execute main function
main