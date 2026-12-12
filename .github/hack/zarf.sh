#!/usr/bin/env bash
set -u
set -o pipefail

declare -a COMPONENTS=("core" "image-controller" "source-watcher")

mkdir -p .direnv
zarf dev find-images --skip-cosign . 2>/dev/null > .direnv/out.yml

for component in "${COMPONENTS[@]}"; do
  export yq_component=$(printf '.components[] | select(.name == "fluxcd-%s") | path | .[1]' "$component")
  echo "::debug::yq_component='${yq_component}'"
  export yq_index=$(yq "$yq_component" zarf.yaml)
  echo "::debug::yq_index='${yq_index}'"
  export yq_images=$(printf '(select(fi == 1) | .components[] | select(.name == "fluxcd-%s") | .images | ... head_comment="") as $img' "$component")
  echo "::debug::yq_images='${yq_images}'"
  export yq_update=$(printf '(select(fi == 0) | .components[%s].images = ($img | sort_by(.name)))' "$yq_index")
  echo "::debug::yq_update='${yq_update}'"
  echo "::debug::debug='${yq_images} | ${yq_update}'"
  yq ea -i "$yq_images | $yq_update" zarf.yaml .direnv/out.yml
done
