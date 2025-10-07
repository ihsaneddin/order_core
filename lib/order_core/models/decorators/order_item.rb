module OrderCore
  module Models
    module Decorators
      module OrderItem

        def self.default_opts
          {
            sku: :sku,
            name: :name,
            description: "",
            currency: "RM",
            price: proc { |line_item|
              line_item.price
            },
            unit_quantity: "pcs",
            quantity: proc {|line_item|
              line_item.quantity
            },
            set_unit_quantity: proc { |line_item| quantity_unit || order_item_unit_quantity },
            set_quantity: proc { |line_item|
              quantity || line_item.quantity
            },
            set_price: proc { |line_item| price || order_item_price },
            set_total_item_amount: proc { |line_item|
              line_item.quantity * line_item.price
            },
            validate: proc { |line_item| true },
            before_set: nil,
            after_set: nil,
            before_unset: nil,
            after_unset: nil,
            before_line_item_destroy: nil,
            after_line_item_destroy: nil
          }
        end

        def self.included base
          base.extend ClassMethods
        end

        module ClassMethods

          def order_item **opts, &block
            return unless ActiveRecord::Base.connection.table_exists?('order_core_line_items')
            if include?(InstanceMethods)
              self.merge_order_item_opts(opts)
              if block_given?
                config = self.order_item_config_class.new(self)
                config.instance_exec(&block)
              end
              return
            end
            default = ::OrderCore::Models::Decorators::OrderItem.default_opts
            Plugins::Models::Concerns::Options.build_options(self, "order_item", default.merge(opts))

            config = self.order_item_config_class.new(self)
            if block_given?
              config.instance_exec(&block)
            end

            class_eval do
              has_many :order_core_line_items, class_name: "OrderCore::LineItem", as: :item
              has_many :order_core_orders, through: :order_core_line_items, source: :order
            end

            class_name = self.base_class.name
            assoc_name = "order_item_of_#{class_name.demodulize.underscore}"
            ::OrderCore::LineItem.class_eval <<-CODE, __FILE__, __LINE__ + 1
              belongs_to "#{assoc_name}_join".to_sym, -> { where(order_core_line_items: { item_type: '#{class_name}' }) }, foreign_key: 'item_id', class_name: '#{class_name}', optional: true
              belongs_to "#{assoc_name}".to_sym, foreign_key: 'item_id', class_name: '#{class_name}', optional: true
            CODE

            ::OrderCore::LineItem.item_classes[assoc_name] = class_name

            include ::Plugins::Models::Concerns::RemoteCallbacks
            include ::Plugins.decorators.inheritables.singleton_methods

            define_inheritable_singleton_method :order_core_line_item_callback do |callback_name, method_name = nil, opts = {}, &block|
              opts = { source: :item, if: true, exclusive: false }.merge(opts)
              callback_for(::OrderCore::LineItem, callback_name, method_name, opts, &block)
              ::OrderCore::LineItem.descendants.each{|subclass| callback_for(subclass, callback_name, method_name, opts, &block) }
            end

            define_inheritable_singleton_method :order_core_order_callback do |callback_name, method_name = nil, opts = {}, &block|
              opts = { source: proc { line_items.map(&:item).compact }, if: true, exclusive: false }.merge(opts)
              callback_for(::OrderCore::Order, callback_name, method_name, opts, &block)
              ::OrderCore::Order.descendants.each{|subclass| callback_for(subclass, callback_name, method_name, opts, &block) }
            end


            include InstanceMethods
          end

        end

        module InstanceMethods

          def order_item_name
            get_order_item_opt(:name)
          end

          def order_item_sku
            get_order_item_opt(:sku)
          end

          def order_item_description
            get_order_item_opt(:description)
          end

          def order_item_currency
            get_order_item_opt(:currency)
          end

          def order_item_price(*args)
            get_order_item_opt(:price)
          end

          def order_item_unit_quantity *args
            get_order_item_opt(:unit_quantity, *args)
          end

          def order_item_quantity(*args)
            get_order_item_opt(:quantity, *args)
          end

          def order_item_set_unit_quantity(*args)
            get_order_item_opt(:set_unit_quantity, *args)
          end

          def order_item_set_quantity *args
            get_order_item_opt(:set_quantity, *args)
          end

          def order_item_set_price *args
            get_order_item_opt(:set_price, *args)
          end

          def order_item_set_total_item_amount *args
            get_order_item_opt(:set_total_item_amount, *args)
          end

          def order_item_validate *args
            get_order_item_opt(:validate, *args)
          end

          def order_item_before_set *args
            get_order_item_opt(:before_set, *args)
          end

          def order_item_after_set *args
            get_order_item_opt(:after_set, *args)
          end

          def order_item_before_unset *args
            get_order_item_opt(:before_unset, *args)
          end

          def order_item_after_unset *args
            get_order_item_opt(:after_unset, *args)
          end

          def order_item_before_line_item_destroy *args
            get_order_item_opt(:before_line_item_destroy, *args)
          end

          def order_item_after_line_item_destroy *args
            get_order_item_opt(:after_line_item_destroy, *args)
          end
        end

      end
    end
  end
end