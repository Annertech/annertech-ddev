#ddev-generated
#annertech-ddev

GITLAB_CI="$APPROOT/.gitlab-ci.yml"

if [[ ! -f "$GITLAB_CI" ]]; then
  warn "GitLab CI: .gitlab-ci.yml not found — skipping CI variable checks"
else

  # ---------------------------------------------------------------------------
  # Extract CI variables
  # ---------------------------------------------------------------------------

  CI_PHP_VERSION=$(grep -E '^[[:space:]]*PHP_VERSION:' "$GITLAB_CI" \
    | head -1 \
    | sed 's/.*PHP_VERSION:[[:space:]]*//' \
    | tr -d '"' \
    | xargs)

  CI_DRUPAL_VERSION=$(grep -E '^[[:space:]]*CI_DRUPAL_VERSION:' "$GITLAB_CI" \
    | head -1 \
    | sed 's/.*CI_DRUPAL_VERSION:[[:space:]]*//' \
    | tr -d '"' \
    | xargs)

  CI_WEB_ROOT=$(grep -E '^[[:space:]]*WEB_ROOT:' "$GITLAB_CI" \
    | head -1 \
    | sed 's/.*WEB_ROOT:[[:space:]]*//' \
    | tr -d '"' \
    | xargs)

  CI_HOSTING_PROVIDER=$(grep -E '^[[:space:]]*HOSTING_PROVIDER:' "$GITLAB_CI" \
    | head -1 \
    | sed 's/.*HOSTING_PROVIDER:[[:space:]]*//' \
    | tr -d '"' \
    | xargs)

  # ---------------------------------------------------------------------------
  # PHP_VERSION ↔ DDEV php_version
  # ---------------------------------------------------------------------------

  DDEV_PHP=$(strip_yaml "$DDEV_CONFIG" \
    | grep -E '^php_version:' \
    | sed 's/php_version:[[:space:]]*//' \
    | tr -d '"' \
    | xargs)

  if [[ -z "$CI_PHP_VERSION" ]]; then
    warn "GitLab CI: PHP_VERSION not found"
  elif [[ -n "$DDEV_PHP" ]]; then
    if [[ "$CI_PHP_VERSION" == "$DDEV_PHP" ]]; then
      pass "PHP $CI_PHP_VERSION matches between DDEV and GitLab CI"
    else
      warn "PHP version mismatch — DDEV: $DDEV_PHP, GitLab CI: $CI_PHP_VERSION"
    fi
  fi

  # ---------------------------------------------------------------------------
  # WEB_ROOT ↔ DDEV docroot
  # ---------------------------------------------------------------------------

  DDEV_DOCROOT=$(strip_yaml "$DDEV_CONFIG" \
    | grep -E '^docroot:' \
    | sed 's/docroot:[[:space:]]*//' \
    | tr -d '"' \
    | xargs)

  if [[ -z "$CI_WEB_ROOT" ]]; then
    warn "GitLab CI: WEB_ROOT not found"
  elif [[ -n "$DDEV_DOCROOT" ]]; then
    if [[ "$CI_WEB_ROOT" == "$DDEV_DOCROOT" ]]; then
      pass "WEB_ROOT matches DDEV docroot ($CI_WEB_ROOT)"
    else
      warn "WEB_ROOT mismatch — DDEV docroot: $DDEV_DOCROOT, GitLab CI: $CI_WEB_ROOT"
    fi
  fi

  # ---------------------------------------------------------------------------
  # HOSTING_PROVIDER ↔ DDEV_UPSTREAM_PROVIDER
  # ---------------------------------------------------------------------------

  EXPECTED_HOSTING_PROVIDER=""

  case "$DDEV_UPSTREAM_PROVIDER" in
    platform|upsun)
      EXPECTED_HOSTING_PROVIDER="platformsh"
      ;;
    acquia)
      EXPECTED_HOSTING_PROVIDER="acquia"
      ;;
    pantheon)
      EXPECTED_HOSTING_PROVIDER="pantheon"
      ;;
    *)
      EXPECTED_HOSTING_PROVIDER="$DDEV_UPSTREAM_PROVIDER"
      ;;
  esac

  if [[ -z "$CI_HOSTING_PROVIDER" ]]; then
    warn "GitLab CI: HOSTING_PROVIDER not found"
  elif [[ -n "$EXPECTED_HOSTING_PROVIDER" ]]; then
    if [[ "$CI_HOSTING_PROVIDER" == "$EXPECTED_HOSTING_PROVIDER" ]]; then
      pass "HOSTING_PROVIDER matches DDEV upstream provider ($CI_HOSTING_PROVIDER)"
    else
      warn "HOSTING_PROVIDER mismatch — DDEV: $EXPECTED_HOSTING_PROVIDER, GitLab CI: $CI_HOSTING_PROVIDER"
    fi
  fi

  # ---------------------------------------------------------------------------
  # CI_DRUPAL_VERSION ↔ installed Drupal core
  # ---------------------------------------------------------------------------

  if [[ -f "$LOCK_FILE" ]]; then

    DRUPAL_VERSION=$(jq -r '
      (.packages[]?, .["packages-dev"][]?)
      | select(.name=="drupal/core")
      | .version
    ' "$LOCK_FILE" 2>/dev/null \
      | sed 's/^v//' \
      | head -1)

    if [[ -n "$DRUPAL_VERSION" ]]; then

      if [[ -z "$CI_DRUPAL_VERSION" ]]; then
        warn "GitLab CI: CI_DRUPAL_VERSION not found"

      elif [[ "$DRUPAL_VERSION" == "$CI_DRUPAL_VERSION" ]]; then
        pass "Drupal $DRUPAL_VERSION satisfies CI_DRUPAL_VERSION ($CI_DRUPAL_VERSION)"

      elif [[ "$DRUPAL_VERSION" == "$CI_DRUPAL_VERSION".* ]]; then
        pass "Drupal $DRUPAL_VERSION satisfies CI_DRUPAL_VERSION ($CI_DRUPAL_VERSION)"

      else
        warn "Drupal version mismatch — Composer: $DRUPAL_VERSION, GitLab CI: $CI_DRUPAL_VERSION"
      fi

    fi
  fi

fi
