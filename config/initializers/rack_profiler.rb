# frozen_string_literal: true

if Rails.env.development? && ENV['DISABLE_MINI_PROFILER'].blank?
  require 'rack-mini-profiler'

  # Rack 3 renamed Rack::File to Rack::Files; keep rack-mini-profiler 3.2 working.
  Rack::File = Rack::Files unless defined?(Rack::File)

  # initialization is skipped so trigger it
  Rack::MiniProfilerRails.initialize!(Rails.application)
end
