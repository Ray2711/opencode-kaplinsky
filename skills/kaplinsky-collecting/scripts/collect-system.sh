#!/usr/bin/env bash
# Collect semi-static system facts and print collected/system YAML sections.
set -euo pipefail

q() {
	local s=$1
	s=${s//\\/\\\\}
	s=${s//\"/\\\"}
	s=${s//$'\n'/ }
	s=${s//$'\t'/ }
	printf '"%s"' "$s"
}

kv() {
	# kv INDENT KEY VALUE [raw]
	local ind=$1 key=$2 val=${3:-} mode=${4:-}
	[[ -n $val ]] || return 0
	if [[ $mode == raw ]]; then
		printf '%*s%s: %s\n' "$ind" '' "$key" "$val"
	else
		printf '%*s%s: %s\n' "$ind" '' "$key" "$(q "$val")"
	fi
}

now_iso() {
	local raw len
	raw=$(date +%Y-%m-%dT%H:%M:%S%z)
	len=${#raw}
	printf '%s:%s' "${raw:0:len-2}" "${raw:len-2:2}"
}

extract_version() {
	local cmd=$1
	shift
	local out ver
	out=$("$cmd" "$@" 2>&1 || true)
	ver=$(printf '%s\n' "$out" | grep -Eo '[0-9]+(\.[0-9]+)+[A-Za-z0-9.+-]*' | head -n 1 || true)
	[[ -n $ver ]] || return 1
	printf '%s' "$ver"
}

version_kv() {
	# version_kv INDENT NAME CMD [ARGS...]
	local ind=$1 name=$2 cmd=$3
	shift 3
	command -v "$cmd" >/dev/null 2>&1 || return 0
	local ver
	if ver=$(extract_version "$cmd" "$@"); then
		printf '%*s%s: %s\n' "$ind" '' "$name" "$(q "$ver")"
	fi
	return 0
}

append_line() {
	# append_line VARNAME LINE
	local var=$1 line=$2
	if [[ -n $line ]]; then
		printf -v "$var" '%s%s\n' "${!var:-}" "$line"
	fi
	return 0
}

append_kv() {
	# append_kv VARNAME INDENT NAME CMD [ARGS...]
	local var=$1
	shift
	append_line "$var" "$(version_kv "$@")"
}

procs_running() {
	local procs=$1
	shift
	local p
	for p in "$@"; do
		if printf '%s\n' "$procs" | grep -Eiq "^([^ ]*/)?${p}$"; then
			printf '%s' "$p"
			return 0
		fi
	done
	return 1
}

OS_KERNEL=$(uname -s)
if [[ $OS_KERNEL == Darwin ]]; then
	FAMILY=macos
else
	FAMILY=linux
fi

if [[ $FAMILY == macos ]]; then
	MAC_DISPLAY_REPORT=$(system_profiler SPDisplaysDataType 2>/dev/null || true)
fi

printf 'schema: 1\n\n'
printf 'collected:\n  at: %s\n  by: "kaplinsky-collecting (bash 1)"\n\n' "$(q "$(now_iso)")"
printf 'system:\n'

section_os() {
	printf '  os:\n'
	if [[ $FAMILY == macos ]]; then
		local v build kernel arch codename=""
		v=$(sw_vers -productVersion 2>/dev/null || true)
		build=$(sw_vers -buildVersion 2>/dev/null || true)
		kernel=$(uname -r)
		arch=$(uname -m)
		case $v in
		15.*) codename=Sequoia ;;
		14.*) codename=Sonoma ;;
		13.*) codename=Ventura ;;
		12.*) codename=Monterey ;;
		11.*) codename="Big Sur" ;;
		10.15*) codename=Catalina ;;
		esac
		kv 4 family macos
		kv 4 name macOS
		kv 4 version "$v"
		kv 4 codename "$codename"
		kv 4 build "$build"
		kv 4 kernel "$kernel"
		kv 4 arch "$arch"
	else
		[[ -r /etc/os-release ]] && . /etc/os-release
		kv 4 family linux
		kv 4 name Linux
		kv 4 version "${VERSION_ID:-}"
		kv 4 codename "${VERSION_CODENAME:-}"
		kv 4 kernel "$(uname -r)"
		kv 4 arch "$(uname -m)"
	fi
}

section_hardware() {
	local model cpu gpu mem ram disk_kb disk
	if [[ $FAMILY == macos ]]; then
		model=$(sysctl -n hw.model 2>/dev/null || true)
		cpu=$(sysctl -n machdep.cpu.brand_string 2>/dev/null || true)
		gpu=$(printf '%s\n' "$MAC_DISPLAY_REPORT" | awk -F': ' '/Chipset Model:/{print $2; exit}')
		mem=$(sysctl -n hw.memsize 2>/dev/null || true)
	else
		model=$(cat /sys/class/dmi/id/product_name 2>/dev/null || true)
		cpu=$(awk -F': ' '/^model name/{print $2; exit}' /proc/cpuinfo 2>/dev/null || true)
		if command -v lspci >/dev/null 2>&1; then
			gpu=$(lspci 2>/dev/null | awk '/ (VGA compatible|3D|Display) controller/{sub(/^[^:]*: [^:]*: /, ""); print; exit}' || true)
		else
			gpu=""
		fi
		mem=$(awk '/^MemTotal:/{print $2 * 1024; exit}' /proc/meminfo 2>/dev/null || true)
	fi
	ram=""
	[[ -n ${mem:-} ]] && ram=$(awk -v b="$mem" 'BEGIN{printf "%d", b/1073741824 + 0.5}')
	disk_kb=$(df -Pk / 2>/dev/null | awk 'NR==2{print $2}' || true)
	disk=""
	[[ -n ${disk_kb:-} ]] && disk=$(awk -v k="$disk_kb" 'BEGIN{printf "%d", k/1048576 + 0.5}')
	printf '  hardware:\n'
	kv 4 model "$model"
	kv 4 cpu "$cpu"
	kv 4 gpu "$gpu"
	if [[ -n $ram ]]; then printf '    ram_gb: %s\n' "$ram"; fi
	if [[ -n $disk ]]; then printf '    disk_gb: %s\n' "$disk"; fi
}

emit_display() {
	# emit_display RESOLUTION [SCALE] [PRIMARY] [INTERNAL]
	local res=$1 scale=${2:-} primary=${3:-} internal=${4:-}
	[[ -n $res ]] || return 0
	if [[ ${DISPLAYS_HEADER:-0} == 0 ]]; then
		printf '  displays:\n'
		DISPLAYS_HEADER=1
	fi
	printf '    - resolution: %s\n' "$(q "$res")"
	if [[ -n $scale ]]; then printf '      scale: %s\n' "$scale"; fi
	if [[ -n $primary ]]; then printf '      primary: %s\n' "$primary"; fi
	if [[ -n $internal ]]; then printf '      internal: %s\n' "$internal"; fi
}

section_displays() {
	DISPLAYS_HEADER=0
	if [[ $FAMILY == macos ]]; then
		local out res scale primary internal
		out=$(printf '%s\n' "$MAC_DISPLAY_REPORT" | awk '
		function trim(s){sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s}
		function flush(){
			if (started && res != "") {
				gsub(/ x /, "x", res)
				printf "%s|%s|%s|%s\n", res, scale, primary, internal
			}
			started = 0; res = ""; scale = ""; primary = ""; internal = ""
		}
		{
			line = trim($0)
			match($0, /^ */); ind = RLENGTH
			if (in_d) {
				if (ind <= 6 && line != "") { flush(); in_d = 0; next }
				if (line ~ /:$/ && ind == 8) { flush(); started = 1; next }
				if (started && index(line, ": ") > 0) {
					key = line; sub(/: .*/, "", key)
					val = substr(line, length(key) + 3)
					if (key == "Resolution") {
						if (val ~ /Retina/) { scale = 2 } else { scale = 1 }
						sub(/ Retina/, "", val)
						res = val
					} else if (key == "Main Display") {
						if (val == "Yes") primary = "true"
					} else if (key == "Connection Type") {
						if (val == "Internal") internal = "true"; else internal = "false"
					}
				}
			}
			if (line == "Displays:") in_d = 1
		}
		END { flush() }
		')
		while IFS='|' read -r res scale primary internal; do
			[[ -n $res ]] || continue
			emit_display "$res" "$scale" "$primary" "$internal"
		done <<<"$out"
	else
		local out res primary
		if command -v xrandr >/dev/null 2>&1; then
			out=$(xrandr --query 2>/dev/null | awk '
			/ connected / {
				prim = ($0 ~ / connected primary /) ? "true" : ""
				for (i = 1; i <= NF; i++) {
					if ($i ~ /^[0-9]+x[0-9]+\+/) {
						split($i, a, "+")
						print a[1] "|" prim
						break
					}
				}
			}
			' || true)
			while IFS='|' read -r res primary; do
				[[ -n $res ]] || continue
				emit_display "$res" "" "$primary" ""
			done <<<"$out"
		fi
	fi
}

section_session() {
	local gui=false ssh=false
	[[ -n ${SSH_CONNECTION:-} ]] && ssh=true
	if [[ $FAMILY == macos ]]; then
		local mgr
		mgr=$(launchctl managername 2>/dev/null || true)
		[[ $mgr == Aqua ]] && gui=true
	else
		[[ -n ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]] && gui=true
	fi
	printf '  session:\n    gui: %s\n    ssh: %s\n' "$gui" "$ssh"
}

section_user() {
	local name home shell shellv locale tz admin sudo
	name=$(id -un)
	home=${HOME:-}
	shell=${SHELL:-}
	shellv=""
	if [[ -n $shell && -x $shell ]]; then
		shellv=$(extract_version "$shell" --version) || shellv=""
	fi
	if [[ -n ${LC_ALL:-} ]]; then
		locale=$LC_ALL
	elif [[ -n ${LANG:-} ]]; then
		locale=$LANG
	elif [[ $FAMILY == macos ]]; then
		locale=$(defaults read -g AppleLocale 2>/dev/null || true)
	else
		locale=$(locale 2>/dev/null | awk -F= '/^LANG=/{print $2; exit}' || true)
	fi
	if [[ $FAMILY == macos ]]; then
		tz=$(readlink /etc/localtime 2>/dev/null | sed 's#.*/zoneinfo/##' || true)
		[[ -n $tz ]] || tz=$(date +%Z)
	else
		tz=$(timedatectl show -p Timezone --value 2>/dev/null || true)
		[[ -n $tz ]] || tz=$(cat /etc/timezone 2>/dev/null || true)
		[[ -n $tz ]] || tz=$(readlink /etc/localtime 2>/dev/null | sed 's#.*/zoneinfo/##' || true)
	fi
	admin=false
	if id -Gn 2>/dev/null | tr ' ' '\n' | grep -Eq '^(admin|sudo|wheel|root)$'; then
		admin=true
	fi
	sudo=""
	if command -v sudo >/dev/null 2>&1; then
		if sudo -n true 2>/dev/null; then
			sudo=nopasswd
		else
			sudo=prompt
		fi
	else
		sudo=none
	fi
	printf '  user:\n'
	kv 4 name "$name"
	kv 4 home "$home"
	kv 4 shell "$shell"
	kv 4 shell_version "$shellv"
	kv 4 locale "$locale"
	kv 4 timezone "$tz"
	printf '    admin: %s\n' "$admin"
	kv 4 sudo "$sudo"
}

section_default_apps() {
	local browser="" mail="" editor="" file_manager="" pdf="" terminal=""
	if [[ $FAMILY == macos ]]; then
		local out
		out=$(defaults read com.apple.LaunchServices/com.apple.launchservices.secure 2>/dev/null | awk '
		function trim(s){sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s}
		function flush(){
			if (role != "" && role != "-") {
				if (scheme == "http" || scheme == "https" || ctype == "com.apple.default-app.web-browser" || ctype == "public.html")
					print "browser|" role
				else if (scheme == "mailto" || ctype == "com.apple.default-app.mail-client")
					print "mail|" role
				else if (ctype == "public.plain-text" || ctype == "public.text" || tag == "txt")
					print "editor|" role
				else if (ctype == "com.adobe.pdf" || tag == "pdf")
					print "pdf|" role
				else if (ctype == "public.folder")
					print "file_manager|" role
			}
			role = ""; scheme = ""; ctype = ""; tag = ""
		}
		BEGIN{in_list = 0; depth = 0}
		{
			if (!in_list) { if (index($0, "LSHandlers =")) in_list = 1; next }
			orig = $0
			o = gsub(/\{/, "{", orig)
			c = gsub(/\}/, "}", orig)
			prev = depth
			depth += o - c
			if (depth > 0) {
				s = trim($0)
				if (s ~ /^LSHandlerRoleAll = /) {
					v = s; sub(/^LSHandlerRoleAll = /, "", v); sub(/;$/, "", v); gsub(/"/, "", v); v = trim(v)
					if (v != "-") role = v
				} else if (s ~ /^LSHandlerURLScheme = /) {
					v = s; sub(/^LSHandlerURLScheme = /, "", v); sub(/;$/, "", v); gsub(/"/, "", v); scheme = trim(v)
				} else if (s ~ /^LSHandlerContentType = /) {
					v = s; sub(/^LSHandlerContentType = /, "", v); sub(/;$/, "", v); gsub(/"/, "", v); ctype = trim(v)
				} else if (s ~ /^LSHandlerContentTag = /) {
					v = s; sub(/^LSHandlerContentTag = /, "", v); sub(/;$/, "", v); gsub(/"/, "", v); tag = trim(v)
				}
				next
			}
			if (prev > 0 && depth == 0) flush()
		}
		' || true)
		local key val
		while IFS='|' read -r key val; do
			[[ -n $key ]] || continue
			case $key in
			browser) [[ -z $browser ]] && browser=$val ;;
			mail) [[ -z $mail ]] && mail=$val ;;
			editor) [[ -z $editor ]] && editor=$val ;;
			file_manager) [[ -z $file_manager ]] && file_manager=$val ;;
			pdf) [[ -z $pdf ]] && pdf=$val ;;
			esac
		done <<<"$out"
		case ${TERM_PROGRAM:-} in
		Apple_Terminal) terminal="Apple Terminal" ;;
		iTerm.app) terminal="iTerm2" ;;
		*) terminal=${TERM_PROGRAM:-} ;;
		esac
	else
		local v
		if command -v xdg-settings >/dev/null 2>&1; then
			v=$(xdg-settings get default-web-browser 2>/dev/null || true)
		else
			v=""
		fi
		if [[ -z $v ]] && command -v xdg-mime >/dev/null 2>&1; then
			v=$(xdg-mime query default x-scheme-handler/http 2>/dev/null || true)
		fi
		browser=${v%.desktop}
		if command -v xdg-mime >/dev/null 2>&1; then
			mail=$(xdg-mime query default x-scheme-handler/mailto 2>/dev/null || true)
			editor=$(xdg-mime query default text/plain 2>/dev/null || true)
			file_manager=$(xdg-mime query default inode/directory 2>/dev/null || true)
			pdf=$(xdg-mime query default application/pdf 2>/dev/null || true)
			mail=${mail%.desktop}
			editor=${editor%.desktop}
			file_manager=${file_manager%.desktop}
			pdf=${pdf%.desktop}
		fi
		local term="${TERM_PROGRAM:-}"
		[[ -n $term ]] && terminal=$term
	fi
	if [[ -n $browser$mail$editor$terminal$file_manager$pdf ]]; then
		printf '  default_apps:\n'
		kv 4 browser "$browser"
		kv 4 mail "$mail"
		kv 4 editor "$editor"
		kv 4 terminal "$terminal"
		kv 4 file_manager "$file_manager"
		kv 4 pdf "$pdf"
	fi
}

decode_hex() {
	printf '%b' "$1"
}

size_to_gb() {
	local s=${1/,/.} num unit mult
	[[ $s =~ ^([0-9.]+)([KMGTP]?)i?B?$ ]] || return 1
	num=${BASH_REMATCH[1]}
	unit=${BASH_REMATCH[2]}
	case $unit in
	T) mult=1024 ;;
	G) mult=1 ;;
	M) mult=0.0009765625 ;;
	K) mult=0.00000095367431640625 ;;
	P) mult=1048576 ;;
	*) mult=0.000000000931322574615 ;;
	esac
	awk -v n="$num" -v m="$mult" 'BEGIN{printf "%.1f", n*m}'
}

section_storage() {
	local printed=0
	if [[ $FAMILY == macos ]]; then
		local mounts mnt info label fs size loc enc size_gb val unit encbool locl
		mounts=$(df -P 2>/dev/null | awk 'NR>1 && match($0, /[0-9]+%[ \t]+/){print substr($0, RSTART+RLENGTH)}' | awk '$0=="/" || $0 ~ /^\/Volumes\// {print}' | awk '!seen[$0]++' || true)
		while IFS= read -r mnt; do
			[[ -n $mnt && -d $mnt ]] || continue
			info=$(diskutil info "$mnt" 2>/dev/null) || continue
			label=$(awk -F': *' '/Volume Name:/{print $2; exit}' <<<"$info")
			fs=$(awk -F': *' '/File System Personality:/{print $2; exit}' <<<"$info")
			size=$(awk -F': *' '/Disk Size:/{print $2; exit}' <<<"$info")
			loc=$(awk -F': *' '/Device Location:/{print $2; exit}' <<<"$info")
			enc=$(awk -F': *' '/Encrypted:/{print $2; exit}' <<<"$info")
			size_gb=""
			if [[ $size =~ ^([0-9.]+)[[:space:]]*(TB|GB|MB|KB) ]]; then
				val=${BASH_REMATCH[1]}
				unit=${BASH_REMATCH[2]}
				case $unit in
				TB) size_gb=$(awk -v v="$val" 'BEGIN{printf "%.1f", v*1024}') ;;
				GB) size_gb=$val ;;
				MB) size_gb=$(awk -v v="$val" 'BEGIN{printf "%.2f", v/1024}') ;;
				KB) size_gb=$(awk -v v="$val" 'BEGIN{printf "%.4f", v/1048576}') ;;
				esac
			fi
			locl=""
			case $(printf '%s' "$loc" | tr '[:upper:]' '[:lower:]') in
			internal) locl=internal ;;
			external) locl=external ;;
			esac
			encbool=""
			case $(printf '%s' "$enc" | tr '[:upper:]' '[:lower:]') in
			yes) encbool=true ;;
			no) encbool=false ;;
			esac
			if [[ $printed == 0 ]]; then
				printf '  storage:\n'
				printed=1
			fi
			printf '    - label: %s\n' "$(q "${label:-$mnt}")"
			kv 6 mount "$mnt"
			kv 6 fstype "$fs"
			if [[ -n $size_gb ]]; then printf '      size_gb: %s\n' "$size_gb"; fi
			kv 6 location "$locl"
			if [[ -n $encbool ]]; then printf '      encrypted: %s\n' "$encbool"; fi
		done <<<"$mounts"
	else
		local line padded type label mnt fs size hot rm loc enc size_gb
		getf() {
			local text=$1 key=$2
			printf '%s' "$text" | sed -n "s/.* $key=\"\\([^\"]*\\)\".*/\\1/p"
		}
		while IFS= read -r line; do
			[[ -n $line ]] || continue
			padded=" $line"
			type=$(getf "$padded" TYPE)
			case $type in
			part | lvm | crypt | raid*) ;;
			*) continue ;;
			esac
			label=$(decode_hex "$(getf "$padded" LABEL)")
			mnt=$(decode_hex "$(getf "$padded" MOUNTPOINT)")
			fs=$(getf "$padded" FSTYPE)
			size=$(getf "$padded" SIZE)
			hot=$(getf "$padded" HOTPLUG)
			rm=$(getf "$padded" RM)
			[[ -z $label && -z $mnt ]] && continue
			case $mnt in
			/run/media/* | /run/mount/*) ;;
			/run/*) continue ;;
			/snap/* | /var/lib/docker/* | /var/lib/containers/*) continue ;;
			esac
			size_gb=$(size_to_gb "$size" 2>/dev/null || true)
			enc=false
			[[ $fs == crypto_LUKS ]] && enc=true
			if [[ $hot == 1 || $rm == 1 ]]; then loc=external; else loc=internal; fi
			if [[ $printed == 0 ]]; then
				printf '  storage:\n'
				printed=1
			fi
			printf '    - label: %s\n' "$(q "${label:-${mnt:-$fs}}")"
			kv 6 mount "$mnt"
			kv 6 fstype "$fs"
			if [[ -n $size_gb ]]; then printf '      size_gb: %s\n' "$size_gb"; fi
			kv 6 location "$loc"
			printf '      encrypted: %s\n' "$enc"
		done <<<"$(lsblk -P -o NAME,LABEL,MOUNTPOINT,FSTYPE,SIZE,HOTPLUG,RM,TYPE 2>/dev/null || true)"
	fi
}

section_package_managers() {
	local lines=""
	if command -v pip3 >/dev/null 2>&1; then
		append_kv lines 4 pip pip3 --version
	elif command -v pip >/dev/null 2>&1; then
		append_kv lines 4 pip pip --version
	fi
	append_kv lines 4 brew brew --version
	append_kv lines 4 uv uv --version
	append_kv lines 4 uvx uvx --version
	append_kv lines 4 pipx pipx --version
	append_kv lines 4 npm npm --version
	append_kv lines 4 pnpm pnpm --version
	append_kv lines 4 yarn yarn --version
	if [[ $FAMILY == linux ]]; then
		append_kv lines 4 apt apt --version
		append_kv lines 4 dnf dnf --version
		append_kv lines 4 pacman pacman --version
		append_kv lines 4 zypper zypper --version
		append_kv lines 4 apk apk --version
		append_kv lines 4 xbps xbps-install -V
		append_kv lines 4 nix nix --version
		append_kv lines 4 rpm-ostree rpm-ostree --version
		append_kv lines 4 flatpak flatpak --version
		append_kv lines 4 snap snap --version
	fi
	if [[ -n $lines ]]; then
		printf '  package_managers:\n%s' "$lines"
	fi
}

xcode_line() {
	if command -v xcodebuild >/dev/null 2>&1; then
		local out ver
		out=$(xcodebuild -version 2>/dev/null | head -n 1) || out=""
		if [[ -n $out ]]; then
			ver=$(printf '%s' "$out" | grep -Eo '[0-9]+(\.[0-9]+)+' | head -n 1) || ver=""
			ver=${ver:-$out}
			printf '    xcode: %s\n' "$(q "$ver")"
			return 0
		fi
	fi
	if command -v xcode-select >/dev/null 2>&1; then
		local p
		p=$(xcode-select -p 2>/dev/null || true)
		if [[ -n $p ]]; then
			printf '    xcode: %s\n' "$(q clt)"
		fi
	fi
	return 0
}

section_tools() {
	local lines=""
	if command -v python3 >/dev/null 2>&1; then
		append_kv lines 4 python3 python3 --version
	elif command -v python >/dev/null 2>&1 && python --version 2>&1 | grep -q '^Python 3'; then
		append_kv lines 4 python3 python --version
	fi
	append_kv lines 4 node node --version
	append_kv lines 4 bun bun --version
	append_kv lines 4 deno deno --version
	append_kv lines 4 go go version
	append_kv lines 4 cargo cargo --version
	append_kv lines 4 java java -version
	append_kv lines 4 git git --version
	append_kv lines 4 gh gh --version
	append_kv lines 4 curl curl --version
	append_kv lines 4 wget wget --version
	append_kv lines 4 jq jq --version
	append_kv lines 4 yq yq --version
	append_kv lines 4 rg rg --version
	append_kv lines 4 fd fd --version
	append_kv lines 4 ffmpeg ffmpeg -version
	append_kv lines 4 sqlite3 sqlite3 --version
	append_kv lines 4 make make --version
	append_kv lines 4 cmake cmake --version
	append_kv lines 4 clang clang --version
	if [[ $FAMILY == macos ]]; then
		append_line lines "$(xcode_line)"
	fi
	append_kv lines 4 shellcheck shellcheck --version
	append_kv lines 4 mise mise --version
	append_kv lines 4 pyenv pyenv --version
	append_kv lines 4 asdf asdf --version
	append_kv lines 4 direnv direnv version
	if [[ -n $lines ]]; then
		printf '  tools:\n%s' "$lines"
	fi
}

section_container() {
	local lines=""
	append_kv lines 4 docker docker --version
	append_kv lines 4 podman podman --version
	if [[ -n $lines ]]; then
		printf '  container:\n%s' "$lines"
	fi
}

section_macos() {
	local arch rosetta=""
	arch=$(uname -m)
	if [[ $arch == arm64 ]]; then
		if [[ -e /Library/Apple/usr/libexec/oah ]] || pkgutil --pkg-info=com.apple.pkg.RosettaUpdateAuto >/dev/null 2>&1; then
			rosetta=true
		else
			rosetta=false
		fi
	fi
	if [[ -n $rosetta ]]; then
		printf '  macos:\n    rosetta: %s\n' "$rosetta"
	fi
}

section_linux() {
	local id=${ID:-} like=${ID_LIKE:-} family init de wm compositor gui_shell stype theme icon_theme boot_mode immutable
	local procs drivers dkms_list gl vk gaming_lines sv sver bv
	case " $id $like " in
	*debian* | *ubuntu*) family=debian ;;
	*rhel* | *fedora* | *centos*) family=rhel ;;
	*arch*) family=arch ;;
	*suse* | *opensuse*) family=suse ;;
	*alpine*) family=alpine ;;
	*nixos*) family=nix ;;
	*) family=other ;;
	esac
	init=$(cat /proc/1/comm 2>/dev/null || true)
	de=${XDG_CURRENT_DESKTOP:-}
	procs=$(ps -eo comm= 2>/dev/null || true)
	stype=${XDG_SESSION_TYPE:-}
	if [[ -z $stype ]]; then
		if [[ -n ${WAYLAND_DISPLAY:-} ]]; then stype=wayland; elif [[ -n ${DISPLAY:-} ]]; then stype=x11; else stype=tty; fi
	fi
	if [[ $stype == wayland ]]; then
		compositor=$(procs_running "$procs" hyprland sway mutter kwin_wayland weston river niri wayfire labwc cosmic-comp) || true
		wm=$compositor
	else
		wm=$(procs_running "$procs" i3 openbox xfwm4 mutter kwin_x11 awesome bspwm dwm fluxbox icewm marco) || true
		compositor=$(procs_running "$procs" picom compton xcompmgr) || true
	fi
	gui_shell=""
	local pair pat label
	for pair in "noctalia:Noctalia" "quickshell:Quickshell" "waybar:Waybar" "eww:Eww" "polybar:Polybar" "ags:AGS"; do
		pat=${pair%%:*}
		label=${pair#*:}
		if printf '%s\n' "$procs" | grep -Eiq "^([^ ]*/)?${pat}([^ ]*)?$"; then
			gui_shell=$label
			break
		fi
	done
	theme=""
	icon_theme=""
	if command -v gsettings >/dev/null 2>&1; then
		theme=$(gsettings get org.gnome.desktop.interface gtk-theme 2>/dev/null | tr -d "'" || true)
		icon_theme=$(gsettings get org.gnome.desktop.interface icon-theme 2>/dev/null | tr -d "'" || true)
	fi
	[[ -z $theme ]] && theme=${GTK_THEME:-}
	if [[ -d /sys/firmware/efi ]]; then boot_mode=uefi; else boot_mode=bios; fi
	immutable=false
	[[ -e /run/ostree-booted ]] && immutable=true

	printf '  linux:\n'
	printf '    distro:\n'
	kv 6 id "$id"
	kv 6 version "${VERSION_ID:-}"
	if [[ -n $like ]]; then
		local flow="" w
		for w in $like; do flow+="${flow:+, }$(q "$w")"; done
		printf '      like: [%s]\n' "$flow"
	fi
	kv 6 family "$family"
	kv 4 init "$init"
	kv 4 desktop_environment "$de"
	kv 4 window_manager "$wm"
	kv 4 compositor "$compositor"
	kv 4 gui_shell "$gui_shell"
	kv 4 session_type "$stype"
	kv 4 theme "$theme"
	kv 4 icon_theme "$icon_theme"
	kv 4 boot_mode "$boot_mode"
	printf '    immutable: %s\n' "$immutable"

	if command -v lspci >/dev/null 2>&1; then
		drivers=$(lspci -k 2>/dev/null | awk '
		function flush(){ if (seen && drv != "") print drv; seen = 0; drv = "" }
		/controller/ { flush(); if ($0 ~ /(VGA compatible|3D|Display) controller/) seen = 1 }
		seen && /Kernel driver in use:/ { sub(/.*Kernel driver in use:[ \t]*/, ""); drv = $0; flush() }
		END { flush() }
		' || true)
		local glines="" drv val nv flavor
		while IFS= read -r drv; do
			[[ -n $drv ]] || continue
			val=kernel
			if [[ $drv == nvidia && -r /proc/driver/nvidia/version ]]; then
				nv=$(awk '{for(i=1;i<=NF;i++) if ($i ~ /^[0-9]+(\.[0-9]+)+$/) {print $i; exit}}' /proc/driver/nvidia/version)
				if grep -q "Open Kernel" /proc/driver/nvidia/version 2>/dev/null; then flavor="open kernel"; else flavor="proprietary"; fi
				[[ -n $nv ]] && val="$nv ($flavor)"
			fi
			glines+="      ${drv}: $(q "$val")"$'\n'
		done <<<"$drivers"
		if [[ -n $glines ]]; then
			printf '    gpu_drivers:\n%s' "$glines"
		fi
	fi
	if command -v dkms >/dev/null 2>&1; then
		dkms_list=$(dkms status 2>/dev/null | cut -d, -f1 | awk '{$1=$1; if ($0 != "") print}' | awk '!seen[$0]++' || true)
		if [[ -n $dkms_list ]]; then
			local dflow="" dl
			while IFS= read -r dl; do
				[[ -n $dl ]] && dflow+="${dflow:+, }$(q "$dl")"
			done <<<"$dkms_list"
			printf '    dkms: [%s]\n' "$dflow"
		fi
	fi
	gl=""
	vk=""
	if command -v glxinfo >/dev/null 2>&1; then
		gl=$(glxinfo -B 2>/dev/null | sed -n 's/.*Mesa \([0-9][0-9.]*\).*/\1/p' | head -n 1 || true)
	fi
	if command -v vulkaninfo >/dev/null 2>&1; then
		vk=$(vulkaninfo --summary 2>/dev/null | awk '/^Vulkan Instance Version:/{print $4; exit}' || true)
	fi
	if [[ -n $gl || -n $vk ]]; then
		printf '    graphics:\n'
		kv 6 mesa "$gl"
		kv 6 vulkan "$vk"
	fi

	gaming_lines=""
	if command -v flatpak >/dev/null 2>&1; then
		sv=$(flatpak list --app --columns=application,version 2>/dev/null | awk -F'\t' 'tolower($1) ~ /steam/ {print $2; exit}' || true)
		bv=$(flatpak list --app --columns=application,version 2>/dev/null | awk -F'\t' 'tolower($1) ~ /bottles/ {print $2; exit}' || true)
		if [[ -n $sv ]]; then
			gaming_lines+="      steam: $(q "$sv (flatpak)")"$'\n'
		fi
		if [[ -n $bv ]]; then
			gaming_lines+="      bottles: $(q "$bv (flatpak)")"$'\n'
		fi
	fi
	if [[ -z ${sv:-} ]] && command -v steam >/dev/null 2>&1; then
		sver=$(extract_version steam --version 2>/dev/null || true)
		[[ -n $sver ]] || sver=installed
		gaming_lines+="      steam: $(q "$sver")"$'\n'
	fi
	local protons="" d pname
	for d in "$HOME/.steam/steam/steamapps/common"/Proton* "$HOME/.steam/root/compatibilitytools.d"/* "$HOME/.local/share/Steam/compatibilitytools.d"/*; do
		[[ -d $d ]] || continue
		pname=$(basename "$d")
		case $pname in
		Proton*) ;;
		*) [[ $d == *compatibilitytools.d/* ]] || continue ;;
		esac
		protons+="${protons:+$'\n'}$pname"
	done
	if [[ -n $protons ]]; then
		local pflow="" pn
		while IFS= read -r pn; do
			[[ -n $pn ]] && pflow+="${pflow:+, }$(q "$pn")"
		done <<<"$(printf '%s\n' "$protons" | awk '!seen[$0]++')"
		gaming_lines+="      proton: [$pflow]"$'\n'
	fi
	append_kv gaming_lines 6 wine wine --version
	append_kv gaming_lines 6 lutris lutris --version
	append_kv gaming_lines 6 heroic heroic --version
	if [[ -z ${bv:-} ]]; then
		append_kv gaming_lines 6 bottles bottles --version
	fi
	append_kv gaming_lines 6 mangohud mangohud --version
	append_kv gaming_lines 6 gamemode gamemoded --version
	append_kv gaming_lines 6 gamescope gamescope --version
	append_kv gaming_lines 6 egs legendary --version
	if [[ -n $gaming_lines ]]; then
		printf '    gaming:\n%s' "$gaming_lines"
	fi
}

section_os
section_hardware
section_displays
section_session
section_user
section_default_apps
section_storage
section_package_managers
section_tools
section_container
if [[ $FAMILY == macos ]]; then
	section_macos
else
	section_linux
fi
