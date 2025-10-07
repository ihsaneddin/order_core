module OrderCore
  module Models
    module Decorators
      autoload :LineItemObject, "order_core/models/decorators/line_item_object"
      autoload :OrderObject, "order_core/models/decorators/order_object"
      autoload :OrderCustomer, "order_core/models/decorators/order_customer"
      autoload :OrderItem, "order_core/models/decorators/order_item"
      autoload :OrderStore, "order_core/models/decorators/order_store"
    end
  end
end