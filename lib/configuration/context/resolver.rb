# frozen_string_literal: true

require_relative "resolver/version"

module Configuration
  module Context
    # Context Resolver permet de résoudre automatiquement la configuration
    # en fonction du contexte de l'application (ex: Rails Current, Thread, etc.)
    #
    # @example Utilisation avec Rails Current
    #   Configuration::Context::Resolver.configure do
    #     Current.configuration_link&.pennylane_api_key
    #   end
    #
    # @example Utilisation avec un hash de configuration
    #   Configuration::Context::Resolver.configure do
    #     {
    #       api_key: Current.api_key,
    #       base_url: Current.base_url
    #     }
    #   end
    #
    # @example Utilisation dans une gem
    #   MyGem::Client.configure do |config|
    #     context_config = Configuration::Context::Resolver.resolve
    #     if context_config
    #       config.api_key = context_config.api_key
    #       config.base_url = context_config.base_url
    #     end
    #   end
    class Resolver
      class << self
        attr_accessor :resolver_proc, :logger

        # Résout la configuration à utiliser en fonction du contexte
        # @return [Object, nil] la configuration à utiliser ou nil si pas de contexte
        def resolve
          return nil unless resolver_proc

          begin
            result = resolver_proc.call
            return nil unless result

            # Si le résultat est déjà un objet de configuration, on le retourne directement
            return result if result.respond_to?(:api_key) || result.respond_to?(:base_url)

            # Si c'est un hash, on crée un objet de configuration avec ces paramètres
            return build_configuration_from_hash(result) if result.is_a?(Hash)

            # Si c'est une string, on considère que c'est une API key
            return build_configuration_from_api_key(result) if result.is_a?(String)

            nil
          rescue StandardError => e
            # En cas d'erreur dans le resolver, on log et on retourne nil
            # pour fallback sur la configuration par défaut
            logger&.warn("ContextResolver error: #{e.message}")
            nil
          end
        end

        # Configure le resolver avec un bloc personnalisé
        # @param block [Proc] le bloc qui retourne la configuration du contexte
        # @yieldreturn [Object, Hash, String, nil] la configuration du contexte
        def configure(&block)
          self.resolver_proc = block
        end

        # Réinitialise le resolver
        def reset!
          self.resolver_proc = nil
        end

        # Vérifie si un resolver est configuré
        # @return [Boolean]
        def configured?
          !resolver_proc.nil?
        end

        private

        # Construit une configuration à partir d'un hash
        # @param hash [Hash] les paramètres de configuration
        # @return [OpenStruct] un objet de configuration
        def build_configuration_from_hash(hash)
          OpenStruct.new(hash)
        end

        # Construit une configuration à partir d'une API key
        # @param api_key [String] la clé API
        # @return [OpenStruct] un objet de configuration avec l'API key
        def build_configuration_from_api_key(api_key)
          OpenStruct.new(api_key: api_key)
        end
      end
    end
  end
end