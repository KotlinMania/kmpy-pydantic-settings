# kmpy-pydantic-settings

Kotlin Multiplatform transliteration scaffold for [pydantic-settings `v2.16.4`][upstream].

- **Upstream archive**: `pydantic_settings-2.16.4.tar.gz`
- **SHA-256**: `673acf91cd87e608bdebb9fe45796ba643714357299f9484642d5601b145b508`
- **License**: `MIT`
- **Kotlin namespace**: `io.github.kotlinmania.pydanticsettings`
- **Package source root**: `tmp/pydantic_settings-2.16.4/pydantic_settings/` (22 package `.py` modules)
- **Upstream source inventory (excl. tests/docs)**: 22 `.py`
- **Sibling `kmpy-*` dependencies**: `kmpy-pydantic`, `kmpy-python-dotenv`, `kmpy-typing-extensions`, `kmpy-typing-inspection`

## Transliteration & Verification

```sh
./scripts/regenerate-python.sh
./scripts/regenerate-python.sh --check
./gradlew test
./gradlew build
```

[upstream]: https://github.com/pydantic/pydantic-settings
