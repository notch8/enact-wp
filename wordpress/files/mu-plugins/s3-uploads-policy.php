<?php
/**
 * Plugin Name: S3 Uploads Policy
 * Description: Keeps the WP Offload Media plugin active (see README.md).
 */

if (!defined('ABSPATH')) {
    exit;
}

const ENACT_S3_UPLOADS_PLUGIN = 'amazon-s3-and-cloudfront/wordpress-s3.php';

add_action('plugins_loaded', function () {
    if (!is_plugin_active(ENACT_S3_UPLOADS_PLUGIN) && file_exists(WP_PLUGIN_DIR . '/' . ENACT_S3_UPLOADS_PLUGIN)) {
        require_once ABSPATH . 'wp-admin/includes/plugin.php';
        activate_plugin(ENACT_S3_UPLOADS_PLUGIN);
    }
});

// Same trick as the two-factor-policy mu-plugin: once active, nothing
// (wp-admin's Deactivate link included) can take it out of active_plugins.
add_filter('pre_update_option_active_plugins', function ($new, $old) {
    $new = (array) $new;
    if (!in_array(ENACT_S3_UPLOADS_PLUGIN, $new, true) && file_exists(WP_PLUGIN_DIR . '/' . ENACT_S3_UPLOADS_PLUGIN)) {
        $new[] = ENACT_S3_UPLOADS_PLUGIN;
    }
    return $new;
}, 10, 2);

add_filter('plugin_action_links_' . ENACT_S3_UPLOADS_PLUGIN, function ($links) {
    unset($links['deactivate'], $links['delete']);
    return $links;
});
