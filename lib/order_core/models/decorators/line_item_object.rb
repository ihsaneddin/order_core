module OrderCore
  module Models
    module Decorators
      module LineItemObject

        extend ActiveSupport::Concern

        module ClassMethods

          def inherited(subclass)
            super(subclass)
            ::OrderCore::Order.define_line_item_subclass_relation(subclass)
          end

          def set_line_item_name lname=nil
            self.line_item_name = self.name.demodulize.underscore
          end

          def define_order_subclass_relation(sub)
            unless reflect_on_association("order_#{sub.order_name.singularize}".to_sym)
              belongs_to "order_#{sub.order_name.singularize}".to_sym, class_name: sub.name, foreign_key: :order_id, optional: true, inverse_of: :line_items
            end
          end

        end

        included do
          include ::Plugins::Models::Concerns::RemoteCallbacks
          include ::Plugins::Models::Concerns::ApiResource
          include ::Plugins::Models::Concerns::TracksTransactionRoot
          include ::Plugins.decorators.method_annotations
          include ::Plugins.decorators.method_decorators
          include ::Plugins::Models::Concerns::Eventable::PublishesEvents

          inheritable_class_attribute :line_item_name
          self.set_line_item_name

        end

      end
    end
  end
end