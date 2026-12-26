#
# Copyright (C) 2025 Salvo Giangreco
# Copyright (C) 2026 UN1CA-d2s-OneUI9 Contributors
#
# Licensed under GNU GPLv3 or later.
#

ROM_VERSION="5.0.0-S26U-OneUI9"

ROM_COMMIT="@$(git rev-parse --short HEAD 2>/dev/null || echo 'localdev')"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    if ! git diff --quiet HEAD --ignore-submodules=dirty -- 2>/dev/null || \
            [ -n "$(git ls-files --others --exclude-standard 2>/dev/null)" ]; then
        ROM_COMMIT+="-dirty"
    fi
fi
