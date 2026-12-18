# frozen_string_literal: true

require_relative '../meta'

module Engine
  module Game
    module G1866
      module Meta
        include Game::Meta

        DEV_STAGE = :beta
        PROTOTYPE = true

        GAME_SUBTITLE = 'Railways of Europe'
        GAME_DESIGNER = 'Simon Cutforth'
        GAME_INFO_URL = 'https://github.com/tobymao/18xx/wiki/1866'
        GAME_LOCATION = 'Western Europe'
        GAME_PUBLISHER = :all_aboard_games
        GAME_RULES_URL = 'https://docs.google.com/document/d/1EH8REWBU68orMZI8M_cZ0Kc8v65YXb1l_ogSEzlz93g'

        PLAYER_RANGE = [3, 6].freeze

        OPTIONAL_RULES = [
          {
            sym: :full_game,
            short_name: 'Full Game (Great Britain and Spain)',
            desc: 'Great Britain and Spain are on the map with their public companies.',
          },
          {
            sym: :company_destinations,
            short_name: 'Company destinations',
            desc: 'Each public company draws a destination in another country. Its next token is placed there for '\
                  'free when it can trace a route to it, and trains running between home and destination double the '\
                  'destination value.',
          },
          {
            sym: :double_town_locations,
            short_name: 'Double town locations',
            desc: 'At setup each double town location becomes a blank hex, a single town or a double town.',
          },
          {
            sym: :city_adjustments,
            short_name: 'City adjustments',
            desc: 'At setup each city without a label or home token may get one fewer or one extra token slot, '\
                  '+10 value, or become a terminus.',
          },
        ].freeze
      end
    end
  end
end
