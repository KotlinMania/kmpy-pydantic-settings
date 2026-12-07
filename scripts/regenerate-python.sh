#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
cli=${PYTHON_KOTLIN_ANTLR:-"$root/../python-kotlin-antlr/build/local-python-proof/python-kotlin-antlr.kexe"}
source_root="$root/tmp/pydantic_settings-2.16.4/pydantic_settings"
output_root="$root/src/common/commonMain/kotlin"
provenance_prefix="upstream-python: pydantic-settings v2.16.4 pydantic_settings-2.16.4/pydantic_settings/"
modules=(
    __init__.py
    exceptions.py
    main.py
    sources/__init__.py
    sources/base.py
    sources/providers/__init__.py
    sources/providers/aws.py
    sources/providers/azure.py
    sources/providers/cli.py
    sources/providers/dotenv.py
    sources/providers/env.py
    sources/providers/gcp.py
    sources/providers/json.py
    sources/providers/nested_secrets.py
    sources/providers/pyproject.py
    sources/providers/secrets.py
    sources/providers/toml.py
    sources/providers/yaml.py
    sources/types.py
    sources/utils.py
    utils.py
    version.py
)
module=
check=false
while (($#)); do
    case $1 in
        --check) check=true; shift ;;
        --module)
            if [[ -z ${2:-} ]]; then
                echo 'Usage: regenerate-python.sh [--check] [--module <Python module>]' >&2
                exit 2
            fi
            found=false
            for m in "${modules[@]}"; do
                if [[ $m == "$2" ]]; then found=true; break; fi
            done
            $found || { echo "Unknown pydantic-settings module: $2" >&2; exit 2; }
            module=$2; shift 2 ;;
        *) echo 'Usage: regenerate-python.sh [--check] [--module <Python module>]' >&2; exit 2 ;;
    esac
done
mkdir -p "$root/build"
scratch=$(mktemp -d "$root/build/regenerate-python.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
"$cli" plan-modules io.github.kotlinmania.pydanticsettings "${modules[@]}" > "$scratch/layout"
selected_outputs=()
while IFS=$'\t' read -r input package output kind; do
    [[ "$kind" == source ]] || { echo "Stub emission is not supported: $input" >&2; exit 2; }
    mkdir -p "$scratch/${output%/*}"
    if [[ -z $module || $module == "$input" ]]; then
        selected_outputs+=("$input"$'\t'"$output")
    fi
done < "$scratch/layout"
(("${#selected_outputs[@]}" > 0))
"$cli" translate-batch \
    --package-prefix io.github.kotlinmania.pydanticsettings \
    --source-root "$source_root" \
    --external-root "pydantic:io.github.kotlinmania.pydantic=$root/../kmpy-pydantic/tmp/pydantic-2.14.4/pydantic" \
    --external-root "typing_extensions:io.github.kotlinmania.typingextensions=$root/../kmpy-typing-extensions/tmp/typing_extensions-4.16.0/src" \
    --external-root "typing_inspection:io.github.kotlinmania.typinginspection=$root/../kmpy-typing-inspection/tmp/typing_inspection-0.4.5/src/typing_inspection" \
    --external-root "dotenv:io.github.kotlinmania.dotenv=$root/../kmpy-python-dotenv/tmp/python-dotenv-1.2.4/src/dotenv" \
    --output-root "$scratch" \
    --provenance-prefix "$provenance_prefix" \
    "${modules[@]}"
for entry in "${selected_outputs[@]}"; do
    input=${entry%%$'\t'*}
    output=${entry#*$'\t'}
    dest="$output_root/$output"
    provenance="// $provenance_prefix$input"
    if [[ -e $dest || -L $dest ]]; then
        if [[ ! -f $dest || -L $dest ]] || [[ $(head -n 1 -- "$dest") != "$provenance" ]]; then
            echo "Refusing to replace a file without matching provenance: $dest" >&2
            exit 2
        fi
    fi
    if $check; then
        cmp "$scratch/$output" "$dest"
    else
        mkdir -p "$output_root/${output%/*}"
        mv -f -- "$scratch/$output" "$dest"
    fi
done
