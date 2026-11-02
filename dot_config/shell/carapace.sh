[[ ${BASH_VERSION:-} == 3.* ]] && { printf 'Error: legacy bash is not supported\n' >&2; return 1; }
[ -d "$HOME/.config/carapace/bin" ] && export PATH="$HOME/.config/carapace/bin:$PATH"

get-env () { echo "${!1}"; }
set-env () { export "$1=$2"; }
unset-env () { unset "$1"; }

_carapace_completer() {
  export COMP_LINE
  export COMP_POINT
  export COMP_TYPE
  export COMP_WORDBREAKS

  declare -x CARAPACE_SHELL=bash
  declare -x CARAPACE_SHELL_ALIASES="$(compgen -a)"
  declare -x CARAPACE_SHELL_BUILTINS="$(compgen -b)"
  declare -x CARAPACE_SHELL_FUNCTIONS="$(compgen -A function)"
  declare -x CARAPACE_SHELL_JOBS="$(jobs 2>/dev/null | while read -r line; do [[ $line =~ \[([0-9]+)\] ]] && echo "%${BASH_REMATCH[1]}"; done)"
  declare -x CARAPACE_SHELL_VARIABLES="$(compgen -v)"

  local command="${COMP_WORDS[0]}" nospace data compline="${COMP_LINE:0:${COMP_POINT}}"

  data=$(echo "${compline}''" | xargs carapace "${command}" bash 2>/dev/null)
  if [ $? -eq 1 ]; then
    data=$(echo "${compline}'" | xargs carapace "${command}" bash 2>/dev/null)
    if [ $? -eq 1 ]; then
    	data=$(echo "${compline}\"" | xargs carapace "${command}" bash 2>/dev/null)
    fi
  fi

  IFS=$'\001' read -r -d '' nospace data <<<"${data}"
  mapfile -t COMPREPLY < <(echo "${data}")
  unset COMPREPLY[-1]

  [ "${nospace}" = true ] && compopt -o nospace
  local IFS=$'\n'
  [[ "${COMPREPLY[*]}" == "" ]] && COMPREPLY=() # fix for mapfile creating a non-empty array from empty command output
}

complete -o noquote -F _carapace_completer 7z act adb age agg agy anchor ansible ansible-config ansible-console ansible-creator ansible-doc ansible-galaxy ansible-inventory ansible-playbook ansible-pull ansible-vault ant apko apptainer apropos aqua ar argo argocd aria2c arp artisan asciinema asdf attrib atuin auditpol autoconf avdmanager aws az azcopy bat batdiff batgrep batman bazel bc bcdboot bcdedit bdehdcfg benthos black bloop boundary brew brotli bru buildctl bun bunx but cal calibre capslock carapace cargo cargo-clippy cargo-fmt cargo-rm cargo-set-version cargo-upgrade cargo-watch cdebug cekit certutil cf-terraforming change charm chdman chezmoi chkdsk chkntfs choco choice chroma chromium cipher circleci clamav-config clamav-milter clambc clamconf clamd clamdscan clamdtop clamonacc clamscan clamsubmit claude clion clip cmd code code-insiders codecov colima comp compact compare composer composite conda conda-content-trust conda-env conky consul convert cosign crc crush cscript csview cue cura curl d2 dagger darktable darktable-cli dart datagrip dataspell dbt dc dcdiag deadcode defrag delta deno devbox devcontainer devenv devpod dfc dict diff diff3 dig direnv diskpart diskraid dism dispdiag dive dlv dms dngconverter dnscmd dnsmasq doas docker docker-buildx docker-compose docker-scan doctl doing dos2unix doskey dotnet drift driverquery dsacls dxdiag ebook-convert egrep electron elvish eventvwr exa exercism expand extract eza faas-cli fastfetch fc fd ffmpeg ffplay ffprobe fgrep find findstr firefox flattemp flutter flyctl fnm forfiles format freeze fsutil ftp ftpd fury fzf gatsby gcloud gdb gdown gdu get-env getmac gh gh-copilot gh-dash gh-stack ghalint ghostty gimp git git-abort git-alias git-archive-file git-authors git-browse git-browse-ci git-brv git-bulk git-changelog git-clang-format git-clear git-clear-soft git-coauthor git-commits-since git-continue git-contrib git-count git-cp git-create-branch git-delete-branch git-delete-gone-branches git-delete-merged-branches git-delete-squashed-branches git-delete-submodule git-delete-tag git-delta git-effort git-extras git-feature git-force-clone git-fork git-fresh-branch git-get git-gh-pages git-graft git-guilt git-ignore git-ignore-io git-info git-local-commits git-lock git-locked git-magic git-merge-into git-merge-repo git-meta git-missing git-mr git-obliterate git-p4 git-paste git-pr git-psykorebase git-pull-request git-reauthor git-rebase-patch git-release git-rename-branch git-rename-file git-rename-remote git-rename-tag git-repl git-reset-file git-root git-rscp git-scp git-sed git-setup git-show-merged-branches git-show-tree git-show-unmerged-branches git-squash git-stamp git-standup git-summary git-svn git-sync git-touch git-undo git-unlock git-unwip git-utimes git-wip gitk gitleaks gitlint gitsign gitui glab glow gm go go-carpet go-tool-asm go-tool-buildid go-tool-cgo go-tool-compile go-tool-covdata go-tool-cover go-tool-dist go-tool-doc go-tool-fix go-tool-link go-tool-mockgen go-tool-nm go-tool-objdump go-tool-pack gocyclo gofmt goimports goland golangci-lint gomplate gonew google-chrome gopls goreleaser goweight gpg gpg-agent gpresult gpupdate gradle grep grit grype gsa gulp gum gunzip gzip hatch hcloud helix helm helmfile helmsman herdr hexchat hexdump hg hl hostname htop http https hugo hunspell hurl hx hyperfine icacls idea identify img2pdf incus inkscape inshellisense ipconfig iqtree3 iredis jar java javac jj jq julia just k3d k3sup k6 k9s kak kak-lsp kcl keytool kitten kitty kmonad kompose kotlin kotlinc ksetup ktlint kubeadm kubebuilder kubectl kubeseal kustomize label lazygit lefthook lf limactl litecli lnav lncrawl lodctr logman logoff lore lpq lpr lua lzma magick make makecab man manage-bde marp maturin mcomix mdbook meld melt micro minikube mise mitmproxy mix mkcert mode mogrify molecule montage more mosh mountvol mousepad mpv msg mshta mvn mycli n-m3u8dl-re nano nbtstat nc ncdu neomutt nerdctl net netcat netsh netstat newman newrelic nfpm ng nilaway nix nix-build nix-channel nix-collect-garbage nix-copy-closure nix-env nix-hash nix-install-package nix-instantiate nix-prefetch-url nix-push nix-shell nix-store nixops nltest node nomad nox npm nslookup nssm ntpd nu nvim oh-my-posh ollama op openfiles openscad openssl openstack optipng orbctl packer pagefileconfig palemoon pandoc pass pathchk pathping patool pause pdfattach pdfdetach pdffonts pdfimages pdfinfo pdfseparate pdfsig pdftocairo pdftohtml pdftoppm pdftops pdftotext pdfunite perfmon pgcli php phpstorm pi picard pigz ping pip pipenv pipx pixi pkgsite pngcheck pnpm podman portqry powercfg powershell pprof present prettybat prettyping print procs pscale pulumi pwsh pycharm pytest python qmk qpdf qprocess qrencode quser qutebrowser qwinsta rails ramalama ranger rclone recover redis-cli reg relog repadmin repair-bde replace restic resume-cli reuse rex rg rider rifle ripsecrets robocopy route rsync rubymine runas rust-analyzer rustc rustdoc rustrover rustup rwinsta saw sc scc schtasks scoop scp script scriptlive scriptreplay sd sdkmanager semver serie set-env setspn sfc sftp shadow shutdown slides slsa-verifier soft sort speedtest-cli sqlite3 ssh ssh-agent ssh-copy-id ssh-keygen starship staticcheck strings stripe subst supervisorctl supervisord svg-term svgcleaner swift syft sysprep systeminfo tailscale talosctl taplo task taskkill tasklist tea telnet templ terminal-browser termux-apt-repo terraform terraform-ls terragrunt terramate tesseract tig timeout tinygo tldr tmate tofu toit.lsp toit.pkg toolbox tor-browser tor-gencert tor-print-ed-signing-cert tor-resolve torsocks tox tracerpt tracert traefik transmission-cli transmission-create transmission-daemon transmission-edit transmission-remote transmission-show tree trivy trufflehog ts tsc tsdiscon tsh tshark tskill tsprof turbo typeperf typst unbrotli unlodctr unlzma unpigz unset-env unxz unzip upower upx uv vagrant vault vercel vhs vi vim viu vivid vlc volta vssadmin vunnel watch watchexec watchgnupg waypoint webstorm wevtutil wezterm wget where whoami winget winsw wire wireshark wishlist wrangler wscript wt xcopy xh xonsh xxhsum xz xzcat yarn yj ykman youtube-dl yt-dlp zellij zig zip zoxide zpaq

