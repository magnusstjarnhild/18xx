# frozen_string_literal: true

require_relative '../../../step/base'

module Engine
  module Game
    module G1866
      module Step
        class DestinationToken < Engine::Step::Base
          ACTIONS = %w[hex_token].freeze

          def actions(entity)
            return [] unless entity == current_entity
            return [] unless @game.can_place_destination_token?(entity)

            ACTIONS
          end

          def auto_actions(entity)
            [Engine::Action::HexToken.new(entity, hex: @game.hex_by_id(entity.destination_coordinates), token_type: :normal)]
          end

          def description
            'Place the destination token'
          end

          def log_skip(_entity); end

          def process_hex_token(action)
            @game.place_destination_token!(action.entity)
            @round.tokened = true
            pass!
          end
        end
      end
    end
  end
end
