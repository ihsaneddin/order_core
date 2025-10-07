module OrderCore
  module Models
    module Decorators
      module OrderStore

        def self.default_opts
          {
            name: :id,
            orders: :order_core_orders
          }
        end

        def self.included base
          base.extend ClassMethods
        end

        module ClassMethods

          def order_store **opts, &block
            return unless ActiveRecord::Base.connection.table_exists?('order_core_orders')
            if include?(InstanceMethods)
              self.merge_order_store_opts(opts)
              if block_given?
                config = self.order_store_config_class.new(self)
                config.instance_exec(&block)
              end
              return
            end
            default = ::OrderCore::Models::Decorators::OrderStore.default_opts
            Plugins::Models::Concerns::Options.build_options(self, "order_store", default.merge(opts))

            config = self.order_store_config_class.new(self)
            if block_given?
              config.instance_exec(&block)
            end

            class_eval do
              has_many :order_core_orders, class_name: "OrderCore::Order", as: :store
            end

            class_name = self.base_class.name
            assoc_name = "order_store_of_#{class_name.demodulize.underscore}"
            ::OrderCore::Order.class_eval <<-CODE, __FILE__, __LINE__ + 1
              belongs_to "#{assoc_name}_join".to_sym, -> { where(order_core_orders: { store_type: '#{class_name}' }) }, foreign_key: 'store_id', class_name: '#{class_name}', optional: true
              belongs_to "#{assoc_name}".to_sym, foreign_key: 'store_id', class_name: '#{class_name}', optional: true
            CODE

            ::OrderCore::Order.store_classes[assoc_name] = class_name

            include ::Plugins::Models::Concerns::RemoteCallbacks
            include ::Plugins.decorators.inheritables.singleton_methods

            define_inheritable_singleton_method :order_core_order_callback do |callback_name, method_name = nil, opts = {}, &block|
              opts = { source: :customer, if: true, exclusive: false }.merge(opts)
              callback_for(::OrderCore::Order, callback_name, method_name, opts, &block)
              ::OrderCore::Order.descendants.each{|subclass| callback_for(subclass, callback_name, method_name, opts, &block) }
            end

            include InstanceMethods
          end

        end

        module InstanceMethods

          def order_store_name
            get_order_store_opt(:name)
          end

          def order_store_orders
            get_order_store_opt(:orders)
          end

        end

      end
    end
  end
end