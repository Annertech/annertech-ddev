#ddev-generated
#annertech-ddev
SOLR_MANIFEST="$APPROOT/.ddev/addon-metadata/solr/manifest.yaml"

if [[ ! -f "$SOLR_MANIFEST" ]]; then
  pass "No Solr add-on installed — project does not use Solr"
else
  SOLR_VERSION=$(strip_yaml "$SOLR_MANIFEST" | grep -E '^version:' | awk -F': ' '{print $2}' | tr -d '"' | xargs)
  SOLR_REPO=$(strip_yaml "$SOLR_MANIFEST" | grep -E '^repository:' | awk -F': ' '{print $2}' | tr -d '"' | xargs)

  case "$SOLR_REPO" in
    ddev/ddev-solr)
      if [[ "$SOLR_VERSION" == "$DDEV_SOLR_CLOUD_VERSION" ]]; then
        pass "ddev-solr version is $DDEV_SOLR_CLOUD_VERSION"
      else
        fail "ddev-solr version '$SOLR_VERSION' is not supported — only $DDEV_SOLR_CLOUD_VERSION is compatible"
        warn "Install the correct version with: 'ddev solr-setup'"
      fi
      ;;
    ddev/ddev-drupal-solr|ddev/ddev-drupal9-solr)
      if [[ "$SOLR_VERSION" == "$DDEV_SOLR_LEGACY_VERSION" ]]; then
        warn "$SOLR_REPO $SOLR_VERSION is deprecated — migrate to ddev/ddev-solr with 'ddev solr-setup'"
      else
        fail "$SOLR_REPO version '$SOLR_VERSION' is not supported — migrate to ddev/ddev-solr with 'ddev solr-setup'"
      fi
      ;;
    *)
      fail "Solr add-on repository is '$SOLR_REPO' — expected 'ddev/ddev-solr'"
      warn "Install the correct add-on with: 'ddev solr-setup'"
      ;;
  esac
fi
