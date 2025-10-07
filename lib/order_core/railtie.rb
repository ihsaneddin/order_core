require 'rails/railtie'

module OrderCore
  class Railtie < ::Rails::Railtie

    initializer 'order_core.initialize' do
      ActiveSupport.on_load(:active_record) do
        include ::OrderCore.decorators.order_customer
        include ::OrderCore.decorators.order_store
        include ::OrderCore.decorators.order_item
      end
    end

  end
end