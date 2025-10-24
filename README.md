# Configuration Context Resolver

A flexible context resolver that allows gems to automatically configure themselves based on application context (Rails Current, Thread variables, etc.).

## Installation

Add this line to your gem's gemspec:

```ruby
spec.add_dependency "configuration-context-resolver"
```

Or add it to your Gemfile:

```ruby
gem 'configuration-context-resolver'
```

## Usage

### Basic Setup

```ruby
require 'configuration-context-resolver'

# Configure the resolver
Configuration::Context::Resolver.configure do
  Current.configuration_link&.api_key
end

# Use in your gem
context_config = Configuration::Context::Resolver.resolve
if context_config
  config.api_key = context_config.api_key
  config.base_url = context_config.base_url
end
```

### With Rails Current

```ruby
# In your Rails app
Configuration::Context::Resolver.configure do
  Current.configuration_link&.pennylane_api_key
end

# In your gem
context_config = Configuration::Context::Resolver.resolve
if context_config
  client = MyGem::Client.new(context_config.api_key)
end
```

### With Hash Configuration

```ruby
Configuration::Context::Resolver.configure do
  {
    api_key: Current.api_key,
    base_url: Current.base_url,
    timeout: Current.timeout
  }
end
```

### With String API Key

```ruby
Configuration::Context::Resolver.configure do
  Current.user&.api_key
end
```

## API

### `configure(&block)`

Configure the resolver with a custom block that returns the context configuration.

### `resolve`

Resolve the configuration from the current context. Returns:
- The configuration object if found
- `nil` if no context or error

### `reset!`

Reset the resolver configuration.

### `configured?`

Check if a resolver is configured.

## Examples

### Pennylane Gem Integration

```ruby
# In your Rails app
Configuration::Context::Resolver.configure do
  Current.configuration_link&.pennylane_api_key
end

# In pennylane-lib-v2
context_config = Configuration::Context::Resolver.resolve
if context_config
  client = Pennylane::V2::Client.new(context_config.api_key)
else
  client = Pennylane::V2::Client.new(Pennylane::V2.configuration)
end
```

### Stripe Gem Integration

```ruby
# In your Rails app
Configuration::Context::Resolver.configure do
  Current.organization&.stripe_api_key
end

# In stripe-lib-v2
context_config = Configuration::Context::Resolver.resolve
if context_config
  client = Stripe::V2::Client.new(context_config.api_key)
else
  client = Stripe::V2::Client.new(Stripe::V2.configuration)
end
```

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).