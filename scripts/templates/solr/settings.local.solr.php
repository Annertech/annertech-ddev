<?php

// #ddev-generated #annertech-ddev (template, "ddev solr-setup" copies it to sites/default without this line).

// Override SOLR configuration for DDEV.
$config['search_api.server.solr']['backend_config']['connector_config']['scheme'] = 'http';
$config['search_api.server.solr']['backend_config']['connector_config']['host'] = 'solr';
$config['search_api.server.solr']['backend_config']['connector_config']['port'] = 8983;
$config['search_api.server.solr']['backend_config']['connector_config']['path'] = '/';
$config['search_api.server.solr']['backend_config']['connector_config']['core'] = 'dev';

// ddev/ddev-solr runs SolrCloud with basic auth, the legacy ddev/ddev-drupal-solr
// a standalone core, so switch the connector only for the former. The stored
// (exported) server keeps its connector. ANNERTECH_SOLR_NO_CLOUD=1 skips this,
// solr:update-config sets it to build the standalone config for Upsun.
$annertech_solr_manifest = '/var/www/html/.ddev/addon-metadata/solr/manifest.yaml';
if (getenv('ANNERTECH_SOLR_NO_CLOUD') !== '1'
  && is_readable($annertech_solr_manifest)
  && preg_match('/^repository:\s*["\']?ddev\/ddev-solr["\']?\s*$/m', (string) file_get_contents($annertech_solr_manifest))) {
  $config['search_api.server.solr']['backend_config']['connector'] = 'solr_cloud_basic_auth';
  $config['search_api.server.solr']['backend_config']['connector_config']['context'] = 'solr';
  // ddev-solr defaults, see .ddev/solr/security.json.
  $config['search_api.server.solr']['backend_config']['connector_config']['username'] = 'solr';
  $config['search_api.server.solr']['backend_config']['connector_config']['password'] = 'SolrRocks';
  $config['search_api.server.solr']['backend_config']['connector_config']['distrib'] = TRUE;
  $config['search_api.server.solr']['backend_config']['connector_config']['stats_cache'] = 'org.apache.solr.search.stats.LRUStatsCache';
  $config['search_api.server.solr']['backend_config']['connector_config']['checkpoints_collection'] = '';
}
unset($annertech_solr_manifest);
