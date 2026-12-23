# Entry point for bash, sourced from ~/.bashrc.

UnixConfig="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

source "$UnixConfig/common/less_setup.sh"
source "$UnixConfig/common/ssh_setup.sh"
source "$UnixConfig/bash/hist_setup.sh"
source "$UnixConfig/bash/prompt_setup.sh"

unset UnixConfig
