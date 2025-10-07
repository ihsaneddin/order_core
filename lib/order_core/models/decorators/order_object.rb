module OrderCore
  module Models
    module Decorators
      module OrderObject

        extend ActiveSupport::Concern

        module ClassMethods

          def inherited(subclass)
            super(subclass)
            ::OrderCore::LineItem.define_order_subclass_relation(subclass)
          end

          def set_order_name name=nil
            self.order_name = self.name.demodulize.underscore
          end

          def define_line_item_subclass_relation sub
            unless reflect_on_association("line_item_#{sub.line_item_name.pluralize}".to_sym)
              has_many(
                "line_item_#{sub.line_item_name.pluralize}".to_sym, -> { where(type: sub.name) },
                class_name: sub.name, foreign_key: :order_id, inverse_of: :order,
                extend: ::Plugins::Models::Extensions::Association::HasManyStiBuildersPatch.call(sub.name)
              )
              accepts_nested_attributes_for "line_item_#{sub.line_item_name.pluralize}".to_sym, allow_destroy: true, reject_if: :all_blank
            end
          end

        end

        included do
          include ::Plugins::Models::Concerns::RemoteCallbacks
          include ::Plugins::Models::Concerns::ApiResource
          include ::Plugins::Models::Concerns::Eventable::PublishesEvents
          include ::Plugins::Models::Concerns::TracksTransactionRoot
          include ::Plugins.decorators.method_annotations
          include ::Plugins.decorators.method_decorators

          inheritable_class_attribute :order_name
          self.set_order_name

        end

      end
    end
  end
end