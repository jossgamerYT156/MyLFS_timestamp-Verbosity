#!/bin/bash
#   What does this do?
#           Checks if an URL/Download is:
#                       Down
#                       Missing
#                       404'd
# So you can correct the URLs BEFORE anything gets built.
## Outputs:
## [<status>] [<Code>] <url>
##

source packages.sh

failedUrls=0
successfulUrls=0
currentlySuccessful=0

declare -A URLS
URLS[PKG_ACL]="$PKG_ACL"
URLS[PKG_ATTR]="$PKG_ATTR"
URLS[PKG_AUTOCONF]="$PKG_AUTOCONF"
URLS[PKG_AUTOMAKE]="$PKG_AUTOMAKE"
URLS[PKG_BASH]="$PKG_BASH"
URLS[PKG_BC]="$PKG_BC"
URLS[PKG_BINUTILS]="$PKG_BINUTILS"
URLS[PKG_BISON]="$PKG_BISON"
URLS[PKG_BZIP2]="$PKG_BZIP2"
URLS[PKG_CHECK]="$PKG_CHECK"
URLS[PKG_COREUTILS]="$PKG_COREUTILS"
URLS[PKG_DEJAGNU]="$PKG_DEJAGNU"
URLS[PKG_DIFFUTILS]="$PKG_DIFFUTILS"
URLS[PKG_E2FSPROGS]="$PKG_E2FSPROGS"
URLS[PKG_ELFUTILS]="$PKG_ELFUTILS"
URLS[PKG_EUDEV]="$PKG_EUDEV"
URLS[PKG_EXPAT]="$PKG_EXPAT"
URLS[PKG_EXPECT]="$PKG_EXPECT"
URLS[PKG_FILE]="$PKG_FILE"
URLS[PKG_FINDUTILS]="$PKG_FINDUTILS"
URLS[PKG_FLEX]="$PKG_FLEX"
URLS[PKG_GAWK]="$PKG_GAWK"
URLS[PKG_GCC]="$PKG_GCC"
URLS[PKG_GDBM]="$PKG_GDBM"
URLS[PKG_GETTEXT]="$PKG_GETTEXT"
URLS[PKG_GLIBC]="$PKG_GLIBC"
URLS[PKG_GMP]="$PKG_GMP"
URLS[PKG_GPERF]="$PKG_GPERF"
URLS[PKG_GREP]="$PKG_GREP"
URLS[PKG_GROFF]="$PKG_GROFF"
URLS[PKG_GRUB]="$PKG_GRUB"
URLS[PKG_GZIP]="$PKG_GZIP"
URLS[PKG_IANAETC]="$PKG_IANAETC"
URLS[PKG_INETUTILS]="$PKG_INETUTILS"
URLS[PKG_INTLTOOL]="$PKG_INTLTOOL"
URLS[PKG_IPROUTE2]="$PKG_IPROUTE2"
URLS[PKG_KBD]="$PKG_KBD"
URLS[PKG_KMOD]="$PKG_KMOD"
URLS[PKG_LESS]="$PKG_LESS"
URLS[PKG_LFSBOOTSCRIPTS]="$PKG_LFSBOOTSCRIPTS"
URLS[PKG_LIBCAP]="$PKG_LIBCAP"
URLS[PKG_LIBFFI]="$PKG_LIBFFI"
URLS[PKG_LIBPIPELINE]="$PKG_LIBPIPELINE"
URLS[PKG_LIBTOOL]="$PKG_LIBTOOL"
URLS[PKG_LINUX]="$PKG_LINUX"
URLS[PKG_M4]="$PKG_M4"
URLS[PKG_MAKE]="$PKG_MAKE"
URLS[PKG_MANDB]="$PKG_MANDB"
URLS[PKG_MANPAGES]="$PKG_MANPAGES"
URLS[PKG_MESON]="$PKG_MESON"
URLS[PKG_MPC]="$PKG_MPC"
URLS[PKG_MPFR]="$PKG_MPFR"
URLS[PKG_NCURSES]="$PKG_NCURSES"
URLS[PKG_NINJA]="$PKG_NINJA"
URLS[PKG_OPENSSL]="$PKG_OPENSSL"
URLS[PKG_PATCH]="$PKG_PATCH"
URLS[PKG_PERL]="$PKG_PERL"
URLS[PKG_PKGCONFIG]="$PKG_PKGCONFIG"
URLS[PKG_PROCPS]="$PKG_PROCPS"
URLS[PKG_PSMISC]="$PKG_PSMISC"
URLS[PKG_PYTHON]="$PKG_PYTHON"
URLS[PKG_PYTHONDOCS]="$PKG_PYTHONDOCS"
URLS[PKG_READLINE]="$PKG_READLINE"
URLS[PKG_SED]="$PKG_SED"
URLS[PKG_SUDO]="$PKG_SUDO"
URLS[PKG_SHADOW]="$PKG_SHADOW"
URLS[PKG_SYSKLOGD]="$PKG_SYSKLOGD"
URLS[PKG_SYSVINIT]="$PKG_SYSVINIT"
URLS[PKG_TAR]="$PKG_TAR"
URLS[PKG_TCL]="$PKG_TCL"
URLS[PKG_TCLDOCS]="$PKG_TCLDOCS"
URLS[PKG_TEXINFO]="$PKG_TEXINFO"
URLS[PKG_TZDATA]="$PKG_TZDATA"
URLS[PKG_UDEVLFS]="$PKG_UDEVLFS"
URLS[PKG_UTILLINUX]="$PKG_UTILLINUX"
URLS[PKG_VIM]="$PKG_VIM"
URLS[PKG_WHEEL]="$PKG_WHEEL"
URLS[PKG_XMLPARSER]="$PKG_XMLPARSER"
URLS[PKG_XZ]="$PKG_XZ"
URLS[PKG_ZLIB]="$PKG_ZLIB"
URLS[PKG_ZSTD]="$PKG_ZSTD"
URLS[PATCH_BZIP2]="$PATCH_BZIP2"
URLS[PATCH_COREUTILS]="$PATCH_COREUTILS"
URLS[PATCH_GLIBC]="$PATCH_GLIBC"
URLS[PATCH_GRUB]="$PATCH_GRUB"
URLS[PATCH_KBD]="$PATCH_KBD"
URLS[PATCH_READLINE]="$PATCH_READLINE"
URLS[PATCH_SYSVINIT]="$PATCH_SYSVINIT"

printf "URL Status Checking\t\tStatus and URLs will appear shortly... (This might take a while.)\n\n"
printf "Currently Successful URLs: 0 (Please Wait...)"

## Init output files
printf 'List of failed URLs\n' > "./failedUrls.txt"
printf '{\n"FailedURLS":[\n' > "./failedUrls.json"

## Collect results for sorted output at the end
results=()
firstFail=true

for key in "${!URLS[@]}"; do
    url="${URLS[$key]}"
    status=$(curl -A "Wget/1.21" -o /dev/null -s -w "%{http_code}" --max-time 10 --connect-timeout 5 -L "$url")
    if [[ "$status" != "200" ]]; then
        results+=("FAIL [$status] $key=$url")
        ((failedUrls++))

        ## Stream directly to TXT
        printf "%s\n" "$url" >> "./failedUrls.txt"

        ## Stream to JSON — comma before entry 2+, not after, so no trailing comma
        if $firstFail; then
            printf '"%s"' "$url" >> "./failedUrls.json"
            firstFail=false
        else
            printf ',\n"%s"' "$url" >> "./failedUrls.json"
        fi
    else
        results+=("OK   [$status] $key")
        ((successfulUrls++))
        ((currentlySuccessful++)) ## Not necessary, but i like redundancy -- Liliana Aizawa
        printf "\rCurrently Successful URLs: %d (Please Wait...)" "$currentlySuccessful"
    fi
done

## Close the JSON
printf '\n]\n}' >> "./failedUrls.json"

## Wipe the progress line cleanly before printing results
printf "\r%-60s\r" ""

## Print sorted: FAILs first, OKs after
printf '%s\n' "${results[@]}" | sort

printf "\nURLs passed : %d\n" "$successfulUrls"
printf "URLs failed : %d\n" "$failedUrls"

if [[ $failedUrls -gt 0 ]]; then
    printf "\nSome URLs need fixing. Check the FAIL lines above.\n"
    exit 1
else
    printf "\nAll URLs are good.\n"
    rm failedUrls.*
    exit 0
fi