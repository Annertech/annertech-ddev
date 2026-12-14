<?php

// #ddev-generated #annertech-ddev (template, "ddev solr-setup" copies it to sites/default without this line).

// Configures the Solr server.
$relationship_name = 'solr';
$solr_server_name = 'solr';
if ($platformsh->hasRelationship($relationship_name)) {
  $platformsh->registerFormatter('drupal-solr', static function ($solr) {
    // Default the solr core name to `collection1` for pre-Solr-6.x instances.
    return [
      'core' => substr($solr['path'], 5) ?: 'solrcore',
      'path' => '',
      'host' => $solr['host'],
      'port' => $solr['port'],
    ];
  });

  // Set the connector configuration to the appropriate value, as defined by the
  // formatter above.
  $config['search_api.server.' . $solr_server_name]['backend_config']['connector_config'] = $platformsh->formattedCredentials($relationship_name, 'drupal-solr');
}
