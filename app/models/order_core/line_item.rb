module OrderCore
  class LineItem < ::OrderCore.config.application_record_base_constant

    include ::OrderCore::Models::Decorators::LineItemObject

    attr_accessor :previous_item, :use_item_data

    has_closure_tree hierarchy_table_name: 'order_core_line_item_hierarchies', dependent: :destroy

    belongs_to :order, class_name: "OrderCore::Order", foreign_key: "order_id"
    belongs_to :store, polymorphic: true, optional: true
    belongs_to :item, polymorphic: true, optional: true
    belongs_to :parent, class_name: "OrderCore::Order", foreign_key: "parent_id", optional: true, counter_cache: "children_count"
    has_many :children, class_name: "OrderCore::Order", foreign_key: "parent_id", dependent: :destroy

    accepts_nested_attributes_for :children, allow_destroy: true, reject_if: :all_blank

    alias_attribute :unit_quantity, :quantity_unit

    before_validation :generate_number

    before_validation do
      self.order ||= parent.order if parent
    end

    after_initialize do
      self.previous_item = item
    end

    with_options unless: :item_exist? do
      before_validation do
        self.unit_quantity ||= 0
        self.quantity ||= 0
        self.price ||= 0
        self.total_item_amount ||= 0
      end
    end

    with_options if: :item_exist? do
      before_save do
        item.order_item_before_set(self) if item.present?
        previous_item.order_item_before_unset(self) if previous_item.present?
      end

      after_save do
        item.order_item_after_set(self) if item.present?
        previous_item.order_item_after_unset(self) if previous_item.present?
      end

      before_destroy do
        item.order_item_before_line_item_destroy(self) if item.present?
      end

      after_destroy do
        item.order_item_after_line_item_destroy(self) if item.present?
      end

      before_validation do
        if valid_item?
          self.unit_quantity ||= item&.order_item_set_unit_quantity(self)
          self.quantity ||= item&.order_item_set_quantity(self)
          self.price ||= item&.order_item_set_price(self)
          self.total_item_amount ||= item&.order_item_set_total_item_amount(self)
        end
      end

      before_validation do
        if valid_item? && self.use_item_data
          self.unit_quantity = item.order_item_set_unit_quantity(self)
          self.quantity = item.order_item_set_quantity(self)
          self.price = item.order_item_set_price(self)
          self.total_item_amount = item.order_item_set_total_item_amount(self)
        end
      end

      validate do
        if valid_item?
          item&.order_item_validate(self)
        else
          errors.add(:item, :invalid)
        end
      end
    end

    validates :number, uniqueness: { scope: [:order_id] }
    validates :quantity, numericality: { greater_than_or_equal_to: 0 }
    validates :price, numericality: { greater_than_or_equal_to: 0 }
    validates :total_item_amount, numericality: { greater_than_or_equal_to: 0 }

    after_save :update_order_total_item_amount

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

    def valid_item?
      item.class.include?(::OrderCore.decorators.order_item::InstanceMethods)
    end

    def item_exist?
      !item.nil?
    end

    class_attribute :item_classes
    class_attribute :store_classes
    self.item_classes = {}
    self.store_classes = {}

    def item_instance
      return item if association(:item).loaded?
      relation = self.class.item_classes.find { |_key, val| val == item_type }&.first
      send(relation) if relation
    end

    def in_same_transaction_as?(record)
      return false unless record.persisted?

      current_tx = self.class.connection.transaction_manager.current_transaction
      record_tx = record.class.connection.transaction_manager.current_transaction

      current_tx == record_tx
    end

    def update_order_total_item_amount
      unless saved_by_nested_save_from?(order)
        order.update_amounts
      end

      # if association(:order).loaded?
      #   unless in_same_transaction_as?(order)
      #     order.update_column(:total_item_amount, order.line_items.sum(&:total_item_amount))
      #   end
      # else
      #   order.update_column(:total_item_amount, order.line_items.sum(&:total_item_amount))
      # end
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
# Table name: order_core_line_items
#
#  id                         :bigint           not null, primary key
#  channel                    :string
#  children_count             :integer
#  currency                   :string
#  data                       :jsonb
#  deleted_at                 :datetime
#  fixed_price                :boolean          default(TRUE)
#  fixed_total_item_amount    :boolean          default(FALSE)
#  instructions               :text
#  item_type                  :string
#  number                     :string(64)       not null
#  platform                   :string
#  price                      :decimal(10, 2)
#  quantity                   :decimal(, )
#  quantity_unit              :string
#  state                      :string
#  token                      :string
#  total_amount               :decimal(10, 2)
#  total_discount_amount      :decimal(10, 2)
#  total_exclusive_tax_amount :decimal(10, 2)
#  total_inclusive_tax_amount :decimal(10, 2)
#  total_item_amount          :decimal(10, 2)
#  total_tax_amount           :decimal(10, 2)
#  type                       :string
#  created_at                 :datetime         not null
#  updated_at                 :datetime         not null
#  item_id                    :bigint
#  order_id                   :bigint
#  parent_id                  :bigint
#  store_id                   :bigint
#  tenant_id                  :bigint
#
# Indexes
#
#  index_order_core_line_items_on_item       (item_type,item_id)
#  index_order_core_line_items_on_number     (number)
#  index_order_core_line_items_on_order_id   (order_id)
#  index_order_core_line_items_on_parent_id  (parent_id)
#  index_order_core_line_items_on_store_id   (store_id)
#  index_order_core_line_items_on_tenant_id  (tenant_id)
#
