class SuperAdmin::InstanceStatusesController < SuperAdmin::ApplicationController
  def show
    @metrics = {}
    chatwoot_version
    sha
    postgres_status
    redis_metrics
    chatwoot_edition
    instance_meta
  end

  def chatwoot_edition
    @metrics['Ấn bản Chatwoot'] = if ChatwootApp.enterprise?
                                     'Enterprise'
                                   elsif ChatwootApp.custom?
                                     'Custom'
                                   else
                                     'Community'
                                   end
  end

  def instance_meta
    @metrics['Di trú cơ sở dữ liệu'] = ActiveRecord::Base.connection.migration_context.needs_migration? ? 'chưa hoàn tất' : 'đã hoàn tất'
  end

  def chatwoot_version
    @metrics['Phiên bản Chatwoot'] = Chatwoot.config[:version]
  end

  def sha
    @metrics['Git SHA'] = GIT_HASH
  end

  def postgres_status
    @metrics['Postgres hoạt động'] = if ActiveRecord::Base.connection.active?
                                       'true'
                                     else
                                       'false'
                                     end
  end

  def redis_metrics
    r = Redis.new(Redis::Config.app)
    if r.ping == 'PONG'
      redis_server = r.info
      @metrics['Redis hoạt động'] = 'true'
      @metrics['Phiên bản Redis'] = redis_server['redis_version']
      @metrics['Số client đang kết nối Redis'] = redis_server['connected_clients']
      @metrics["Cài đặt 'maxclients' của Redis"] = redis_server['maxclients']
      @metrics['Bộ nhớ Redis đã dùng'] = redis_server['used_memory_human']
      @metrics['Bộ nhớ Redis cao nhất'] = redis_server['used_memory_peak_human']
      @metrics['Tổng bộ nhớ khả dụng của Redis'] = redis_server['total_system_memory_human']
      @metrics["Cài đặt 'maxmemory' của Redis"] = redis_server['maxmemory']
      @metrics["Cài đặt 'maxmemory_policy' của Redis"] = redis_server['maxmemory_policy']
    end
  rescue Redis::CannotConnectError
    @metrics['Redis hoạt động'] = false
  end
end
