require 'sidekiq'
require 'sidekiq-scheduler'

module OrderCore
  class Engine < ::Rails::Engine
    isolate_namespace OrderCore
    config.generators.api_only = true

    config.before_initialize do
      OrderCore.config.bus do |bus|
        bus.create(:order_core)
        bus.clear(:order_core)
        %i[
          order_created
          order_updated
          order_destroyed
          order_line_item_created
          order_line_item_updated
          order_line_item_destroyed
        ].each { |event_name| bus.register(:order_core, event_name) }

      end
    end

  end
end
