module OrderCore
  module Decorators

    def self.order_customer
      ::OrderCore::Models::Decorators::OrderCustomer
    end

    def self.order_store
      ::OrderCore::Models::Decorators::OrderStore
    end

    def self.order_item
      ::OrderCore::Models::Decorators::OrderItem
    end

  end
end