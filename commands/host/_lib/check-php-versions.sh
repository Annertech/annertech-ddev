#ddev-generated
#annertech-ddev

if [[ ! -f "$DDEV_CONFIG" ]]; then
  warn "PHP version checks: .ddev/config.yaml not found"
  return
fi

DDEV_PHP=$(strip_yaml "$DDEV_CONFIG" \
  | grep -E '^php_version:' \
  | sed 's/php_version:[[:space:]]*//' \
  | tr -d '"' \
  | xargs)

if [[ -z "$DDEV_PHP" ]]; then
  warn "PHP version checks: php_version not found in .ddev/config.yaml"
  return
fi

# ---------------------------------------------------------------------------
# DDEV minimum supported version
# ---------------------------------------------------------------------------

if [[ "$(printf '%s\n' "$PHP_MIN" "$DDEV_PHP" | sort -V | head -1)" != "$PHP_MIN" ]]; then
  warn "PHP $DDEV_PHP in DDEV config is below minimum supported version ($PHP_MIN)"
fi

# ---------------------------------------------------------------------------
# GitLab CI
# ---------------------------------------------------------------------------

if [[ -n "$CI_FILE" && -f "$CI_FILE" ]]; then

  CI_PHP=$(grep -E '^[[:space:]]*PHP_VERSION:' "$CI_FILE" \
    | head -1 \
    | sed 's/.*PHP_VERSION:[[:space:]]*//' \
    | tr -d '"' \
    | xargs)

  if [[ -n "$CI_PHP" ]]; then
    if [[ "$CI_PHP" == "$DDEV_PHP" ]]; then
      pass "PHP $DDEV_PHP matches between DDEV and GitLab CI"
    else
      warn "PHP version mismatch — DDEV: $DDEV_PHP, GitLab CI: $CI_PHP"
    fi

    if [[ "$(printf '%s\n' "$PHP_MIN" "$CI_PHP" | sort -V | head -1)" != "$PHP_MIN" ]]; then
      warn "PHP $CI_PHP in .gitlab-ci.yml is below minimum supported version ($PHP_MIN)"
    fi
  else
    warn "GitLab CI: PHP_VERSION not found"
  fi

fi

# ---------------------------------------------------------------------------
# Upsun / Platform.sh
# ---------------------------------------------------------------------------

if [[ -n "$APP_YAML" ]] && [[ -f "$APP_YAML" ]]; then

  UPSUN_PHP=$(strip_yaml "$APP_YAML" \
    | grep -E '^[[:space:]]*type:' \
    | grep 'php:' \
    | sed 's/.*php:\([0-9.]*\).*/\1/' \
    | xargs)

  if [[ -n "$UPSUN_PHP" ]]; then

    if [[ "$UPSUN_PHP" == "$DDEV_PHP" ]]; then
      pass "PHP $DDEV_PHP matches between DDEV and Upsun"
    else
      fail "PHP version mismatch — DDEV: $DDEV_PHP, Upsun: $UPSUN_PHP"
    fi

    if [[ "$(printf '%s\n' "$PHP_MIN" "$UPSUN_PHP" | sort -V | head -1)" != "$PHP_MIN" ]]; then
      warn "PHP $UPSUN_PHP in .platform.app.yaml is below minimum supported version ($PHP_MIN)"
    fi

  fi

fi
