module SuperAdmin::NavigationHelper
  RESOURCE_NAME_LABELS = {
    'account' => 'Tài khoản',
    'user' => 'Người dùng',
    'platform_app' => 'Ứng dụng Platform',
    'agent_bot' => 'Agent Bot',
    'platform_banner' => 'Banner Platform',
    'access_token' => 'Mã truy cập',
    'installation_config' => 'Cấu hình cài đặt',
    'account_user' => 'Người dùng tài khoản'
  }.freeze

  def display_resource_name(resource_name)
    RESOURCE_NAME_LABELS.fetch(resource_name.to_s, resource_name.to_s.tr('_', ' ').titleize)
  end

  def settings_open?
    params[:controller].in? %w[super_admin/settings super_admin/app_configs]
  end

  def settings_pages
    features = SuperAdmin::FeaturesHelper.available_features.select do |_feature, attrs|
      attrs['config_key'].present? && attrs['enabled']
    end

    # Add general at the beginning
    general_feature = [['general', { 'config_key' => 'general', 'name' => 'Cài đặt chung' }]]

    general_feature + features.to_a
  end
end
