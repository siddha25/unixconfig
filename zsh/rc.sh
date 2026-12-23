# Entry point for zsh, sourced from ~/.zshrc.

UnixConfig="${${(%):-%x}:A:h:h}"

source "$UnixConfig/common/less_setup.sh"
source "$UnixConfig/common/ssh_setup.sh"
source "$UnixConfig/zsh/hist_setup.sh"
source "$UnixConfig/zsh/prompt_setup.sh"

unset UnixConfig
