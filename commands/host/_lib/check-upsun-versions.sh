#ddev-generated
#annertech-ddev
if [[ ! -f "$DDEV_CONFIG" ]]; then
  warn "Upsun: .ddev/config.yaml not found — skipping version checks"
else

  if [[ -f "$SERVICES_FILE" && -n "$DDEV_DB_VERSION" && -n "$DDEV_DB_TYPE" ]]; then
    UPSUN_DB_VERSION=$(strip_yaml "$SERVICES_FILE" | grep -E "type:.*${DDEV_DB_TYPE}:" | head -1 | sed 's/.*:\([0-9.]*\).*/\1/' | xargs)
    if [[ -n "$UPSUN_DB_VERSION" ]]; then
      if [[ "$DDEV_DB_VERSION" == "$UPSUN_DB_VERSION" ]]; then
        pass "Database $DDEV_DB_TYPE:$DDEV_DB_VERSION matches between DDEV and Upsun"
      else
        fail "Database version mismatch — DDEV: $DDEV_DB_TYPE:$DDEV_DB_VERSION, Upsun: $DDEV_DB_TYPE:$UPSUN_DB_VERSION"
      fi
    fi
  fi

  if [[ -f "$SERVICES_FILE" ]]; then
    UPSUN_REDIS_VERSION=$(strip_yaml "$SERVICES_FILE" | grep -E "type:.*redis:" | head -1 | sed 's/.*redis:\([0-9.]*\).*/\1/' | xargs)
    if [[ -n "$UPSUN_REDIS_VERSION" ]]; then
      if [[ "$(printf '%s\n' "$REDIS_REQUIRED_VERSION" "$UPSUN_REDIS_VERSION" | sort -V | head -1)" != "$REDIS_REQUIRED_VERSION" ]]; then
        warn "Redis version $UPSUN_REDIS_VERSION in services.yaml is below required version ($REDIS_REQUIRED_VERSION)"
      else
        pass "Redis $UPSUN_REDIS_VERSION meets required version ($REDIS_REQUIRED_VERSION)"
      fi
    fi
  fi

  if [[ -f "$SERVICES_FILE" ]]; then
    UPSUN_SOLR_VERSION=$(strip_yaml "$SERVICES_FILE" | grep -E "type:.*solr:" | head -1 | sed 's/.*solr:\([0-9.]*\).*/\1/' | xargs)
    if [[ -n "$UPSUN_SOLR_VERSION" ]]; then
      if [[ "$(printf '%s\n' "$UPSUN_SOLR_MIN" "$UPSUN_SOLR_VERSION" | sort -V | head -1)" != "$UPSUN_SOLR_MIN" ]]; then
        warn "Solr version $UPSUN_SOLR_VERSION in services.yaml is below required version ($UPSUN_SOLR_MIN)"
      else
        pass "Solr $UPSUN_SOLR_VERSION meets required version ($UPSUN_SOLR_MIN)"
      fi
    fi
  fi
fi
