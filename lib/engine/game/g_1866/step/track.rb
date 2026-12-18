# frozen_string_literal: true

require_relative '../../../step/track'

module Engine
  module Game
    module G1866
      module Step
        class Track < Engine::Step::Track
          def actions(entity)
            return [] if @game.game_end_triggered_last_round?

            super
          end

          def round_state
            super.merge(track_layers: [])
          end

          def setup
            super
            entity = current_entity
            @round.track_layers = @game.major_national_corporation?(entity) ? @game.major_national_track_layers(entity) : []
          end

          def pass_description
            return super unless track_layer

            'Skip (Track)'
          end

          def track_layer
            @round.track_layers.first if @game.major_national_corporation?(current_entity)
          end

          def available_hex(entity, hex)
            return nil if @game.national_corporation?(entity) && !@game.hex_within_national_region?(entity, hex)
            return nil if @game.corporation?(entity) && !@game.hex_operating_rights?(entity, hex)

            super
          end

          def buying_power(entity)
            @game.buying_power_with_loans(entity)
          end

          def can_lay_tile?(entity)
            action = get_tile_lay(entity)
            return false unless action

            (buying_power(entity) >= action[:cost]) && (action[:lay] || action[:upgrade])
          end

          def get_tile_lay(entity)
            return if @game.major_national_corporation?(entity) && !track_layer

            action = super
            return unless action
            return action if @game.national_corporation?(entity)

            action[:upgrade] = @round.num_upgraded_track < @game.class::TILE_LAYS_UPGRADE[@game.phase.name]
            action
          end

          def lay_tile_action(action, entity: nil, spender: nil)
            hex = action.hex
            old_tile = hex.tile
            tile_frame = old_tile.frame
            super

            old_tile.reframe!(nil)
            hex.tile.reframe!(tile_frame.color, tile_frame.color2) if tile_frame
            @game.add_extra_city_slot!(hex)
          end

          def tile_lay_index
            return 0 if @game.major_national_corporation?(current_entity)

            super
          end

          def log_skip(entity)
            if @game.game_end_triggered_last_round?
              @log << "Last round, #{entity.name} may not lay any track"
              return
            end

            super
          end

          def process_lay_tile(action)
            entity = action.entity
            hex = action.hex
            if @game.national_corporation?(entity) && !@game.hex_within_national_region?(entity, hex)
              raise GameError, 'Cannot lay or upgrade tiles outside the nationals region'
            end
            if @game.corporation?(entity) && !@game.hex_operating_rights?(entity, hex)
              raise GameError, 'Cannot lay or upgrade tiles without operating rights in the selected region'
            end

            super
            @game.after_lay_tile(entity)
            next_track_layer! if @game.major_national_corporation?(entity)
          end

          def process_pass(action)
            return super unless track_layer

            @log << "#{track_layer.name} passes laying track for #{action.entity.name}"
            next_track_layer!
          end

          def next_track_layer!
            @round.track_layers.shift
            pass! unless track_layer
          end

          def try_take_loan(entity, price)
            return if !price.positive? || price <= entity.cash

            @game.take_loan(entity) while entity.cash < price
          end

          def upgradeable_tiles(_entity, hex)
            return super if @game.class::C_TILE_LABEL.include?(hex.tile.label.to_s)

            super.group_by(&:color).values.flat_map do |group|
              max_edges = group.map { |t| t.edges.length }.max
              group.select { |t| t.edges.size == max_edges }
            end
          end
        end
      end
    end
  end
end
