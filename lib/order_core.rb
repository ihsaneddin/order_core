require "order_core/version"
require "order_core/engine"
require 'alba'
require 'plugins'
require 'grape'
require 'grape-entity'
require 'closure_tree'

module OrderCore

  autoload :Configuration, "order_core/configuration"
  autoload :Controllers, "order_core/controllers"
  autoload :Models, "order_core/models"
  autoload :Grape, "order_core/grape"
  autoload :Errors, "order_core/errors"

  autoload :Decorators, "order_core/decorators"

  mattr_accessor :configuration
  @@configuration = Configuration

  def self.config
    @@configuration
  end

  def self.setup &block
    config.setup &block
  end

  def self.decorators
    Decorators
  end

end

require "order_core/railtie"