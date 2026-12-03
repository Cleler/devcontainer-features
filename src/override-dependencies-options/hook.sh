# shellcheck shell=bash
# Read by every non-interactive bash script (BASH_ENV, set by the feature override-dependencies-options). During the
# installation of a feature it forces the options that the user asked to override; anywhere else it does nothing.
#
# The CLI runs each feature from its own folder, with a generated wrapper (devcontainer-features-install.sh) that says its
# reference (Id) and its version, and a devcontainer-features.env file with one NAME="value" line per option. The options
# are in the environment of install.sh, so exporting a new value here, before the script reads it, overrides it.

__odo_apply() {
    local rules=/usr/local/share/override-dependencies-options/rules
    [ -s "${rules}" ] || return 0
    # Only in the folder of a feature being installed
    [ -f ./devcontainer-features-install.sh ] && [ -f ./devcontainer-features.env ] && [ -f ./install.sh ] || return 0
    # Once per feature: the scripts started by install.sh read this hook again
    [ "${__ODO_DONE:-}" = "${PWD}" ] && return 0
    export __ODO_DONE="${PWD}"

    local id version prefix v candidates line name value rest tag n opt seen
    id="$(sed -n "s/^echo 'Id  *: \(.*\)'\$/\1/p" ./devcontainer-features-install.sh | head -n 1)"
    version="$(sed -n "s/^echo 'Version  *: \(.*\)'\$/\1/p" ./devcontainer-features-install.sh | head -n 1)"
    # A local feature has no reference ("Unknown"): it cannot be targeted
    case "${id}" in '' | Unknown | *override-dependencies-options) return 0 ;; esac

    # The CLI turns a name into a variable name: upper case, anything but letters, digits and _ becomes _
    prefix="$(printf '%s' "${id}" | tr 'a-z' 'A-Z' | sed 's/[^A-Z0-9_]/_/g')"
    v="$(printf '%s' "${version}" | sed 's/[^0-9A-Za-z]/_/g')"

    # The rules that target this feature: NAME is <PREFIX>_[<version digits>_]<OPTION>
    candidates=""
    while IFS= read -r line || [ -n "${line}" ]; do
        name="${line%%=*}"
        value="${line#*=}"
        case "${name}" in "${prefix}_"*) ;; *) continue ;; esac
        rest="${name#"${prefix}_"}"
        tag=""
        while [[ "${rest}" =~ ^([0-9]+)_(.+)$ ]]; do
            tag="${tag}${tag:+_}${BASH_REMATCH[1]}"
            rest="${BASH_REMATCH[2]}"
        done
        # The version of the rule (2, 2_7...) has to start the version of the feature
        if [ -n "${tag}" ]; then
            case "${v}_" in "${tag}_"*) ;; *) continue ;; esac
        fi
        # Only an option that the feature declares: its default value is in its own file
        grep -q "^${rest}=" ./devcontainer-features.env || continue
        n=0
        [ -z "${tag}" ] || n=$(($(printf '%s' "${tag}" | tr -cd '_' | wc -c) + 1))
        candidates="${candidates}${n} ${rest} ${value}"$'\n'
    done < "${rules}"

    # The most precise version wins (2.7 before 2 before no version)
    seen="|"
    while read -r n opt value; do
        [ -n "${opt}" ] || continue
        case "${seen}" in *"|${opt}|"*) continue ;; esac
        seen="${seen}${opt}|"
        echo "[override-dependencies-options] ${id} ${version}: ${opt}=${value} (was ${!opt:-unset})"
        export "${opt}=${value}"
    done <<< "$(printf '%s' "${candidates}" | sort -rn)"
    return 0
}
__odo_apply || true
unset -f __odo_apply
