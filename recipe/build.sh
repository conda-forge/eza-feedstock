#!/usr/bin/env bash

set -o xtrace -o nounset -o pipefail -o errexit

export CARGO_PROFILE_RELEASE_STRIP=symbols
export CARGO_PROFILE_RELEASE_LTO=fat

if [[ "${target_platform}" == linux-* ]]; then
    export CARGO_BUILD_RUSTFLAGS="${CARGO_BUILD_RUSTFLAGS:-} -C link-arg=${CONDA_BUILD_SYSROOT}/usr/lib64/libc_nonshared.a"
fi

cargo-bundle-licenses \
	--format yaml \
	--output THIRDPARTY.yml

# build statically linked binary with Rust
cargo install --no-track --locked --root "$PREFIX" --path .

# Install shell completions
mkdir -p \
    ${PREFIX}/etc/bash_completion.d \
    ${PREFIX}/share/fish/vendor_completions.d \
    ${PREFIX}/share/zsh/site-functions

cp completions/bash/eza ${PREFIX}/etc/bash_completion.d/
cp completions/zsh/_eza ${PREFIX}/share/zsh/site-functions/
cp completions/fish/eza.fish ${PREFIX}/share/fish/vendor_completions.d/

# Install man pages
if [[ "${target_platform}" != "linux-ppc64le" ]]; then
    mkdir -p ${PREFIX}/share/man/man1 ${PREFIX}/share/man/man5
    for page in eza.1 eza_colors.5 eza_colors-explanation.5; do
        sed "s/\$version/v${PKG_VERSION}/g" "man/${page}.md" \
            | pandoc --standalone -f markdown -t man \
            > "${PREFIX}/share/man/man${page##*.}/${page}"
    done
fi
