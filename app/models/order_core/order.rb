module OrderCore
  class Order < ::OrderCore.config.application_record_base_constant

    include ::OrderCore::Models::Decorators::OrderObject

    has_closure_tree hierarchy_table_name: 'order_core_order_hierarchies', dependent: :destroy

    belongs_to :store, polymorphic: true, optional: true
    belongs_to :customer, polymorphic: true, optional: true
    has_many :line_items, class_name: "OrderCore::LineItem", foreign_key: "order_id", counter_cache: "line_items_count", dependent: :destroy
    accepts_nested_attributes_for :line_items, allow_destroy: true, reject_if: :all_blank

    before_validation :generate_number

    validates :number, uniqueness: { scope: [:store_id, :store_type] }

    validate do
      errors.add(:customer, :invalid) unless valid_customer? if customer
      errors.add(:store, :invalid) unless valid_store? if store
    end

    inheritable_class_attribute :automatic_amounts_calculation

    after_save do
      if self.class.automatic_amounts_calculation
        update_amounts!
      end
    end

    def update_amounts!
      update_columns(line_items.reload.inject({total_item_amount: 0, total_amount: 0, total_tax_amount: 0, total_discount_amount: 0, total_exclusive_tax_amount: 0, total_inclusive_tax_amount: 0}) do |hash, li|
        hash[:total_item_amount] += li.total_item_amount
        hash[:total_amount] += li.total_amount
        hash[:total_discount_amount] += li.total_discount_amount
        hash[:total_tax_amount] += li.total_tax_amount
        hash[:total_inclusive_tax_amount] += li.total_inclusive_tax_amount
        hash[:total_exclusive_tax_amount] += li.total_exclusive_tax_amount
        hash
      end)
    end

    def valid_customer?
      customer.class.include?(::OrderCore.decorators.order_customer::InstanceMethods)
    end

    def valid_store?
      store.class.include?(::OrderCore.decorators.order_store::InstanceMethods)
    end

    def total_item_amount
      if fixed_total_item_amount
        super
      else
        if amount = super
          amount + calculate_total_children_item_amount
        else
          calculate_total_children_item_amount
        end
      end
    end

    class_attribute :customer_classes
    class_attribute :store_classes
    self.customer_classes = {}
    self.store_classes = {}

    def customer_instance
      return customer if association(:customer).loaded?
      relation = self.class.customer_classes.find { |_key, val| val == customer_type }&.first
      send(relation) if relation
    end

    def store_instance
      return store if association(:store).loaded?
      relation = self.class.store_classes.find { |_key, val| val == store_type }&.first
      send(relation) if relation
    end

    def calculate_total_children_item_amount
      amount = children.sum{|child| child.total_item_amount }
      if amount != total_children_item_amount
        if persisted?
          update_column(:total_children_item_amount, amount)
        else
          self.total_children_item_amount= amount
        end
      end
      amount
    end

    def generate_number
      self.number ||= "#{(Time.now.to_f * 1000).to_i}"
    end

  end
end

# == Schema Information
#
# Table name: order_core_orders
#
#  id                         :bigint           not null, primary key
#  channel                    :string
#  children_count             :integer
#  currency                   :string
#  customer_identification    :string
#  customer_type              :string
#  data                       :jsonb
#  deleted_at                 :datetime
#  description                :text
#  fixed_total_item_amount    :boolean          default(FALSE)
#  instructions               :text
#  line_items_count           :integer
#  name                       :string
#  number                     :string(64)       not null
#  order_type                 :string
#  platform                   :string
#  state                      :string
#  token                      :string
#  total_amount               :decimal(10, 2)
#  total_discount_amount      :decimal(10, 2)
#  total_exclusive_tax_amount :decimal(10, 2)
#  total_item_amount          :decimal(10, 2)
#  total_tax_amount           :decimal(10, 2)
#  type                       :string
#  created_at                 :datetime         not null
#  updated_at                 :datetime         not null
#  customer_id                :bigint
#  parent_id                  :bigint
#  store_id                   :bigint
#  tenant_id                  :bigint
#
# Indexes
#
#  index_order_core_orders_on_customer   (customer_type,customer_id)
#  index_order_core_orders_on_number     (number)
#  index_order_core_orders_on_parent_id  (parent_id)
#  index_order_core_orders_on_store_id   (store_id)
#  index_order_core_orders_on_tenant_id  (tenant_id)
#
