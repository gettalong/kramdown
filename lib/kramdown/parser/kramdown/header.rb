# -*- coding: utf-8; frozen_string_literal: true -*-
#
#--
# Copyright (C) 2009-2026 Thomas Leitner <t_leitner@gmx.at>
#
# This file is part of kramdown which is licensed under the MIT.
#++
#

require 'kramdown/parser/kramdown/block_boundary'

module Kramdown
  module Parser
    class Kramdown

      SETEXT_HEADER_START = /^#{OPT_SPACE}(?<contents>[^ \t].*)\n(?<level>[-=])[-=]*[ \t\r\f\v]*\n/

      # Parse the Setext header at the current location.
      def parse_setext_header
        return false unless after_block_boundary?
        text, id = parse_header_contents
        return false if text.empty?
        add_header(@src["level"] == '-' ? 2 : 1, text, id)
        true
      end
      define_parser(:setext_header, SETEXT_HEADER_START)

      ATX_HEADER_START = /^(?<level>\#{1,6})[\t ]*(?<contents>[^ \t].*)\n/

      # Parse the Atx header at the current location.
      def parse_atx_header
        return false unless after_block_boundary?
        text, id = parse_header_contents
        text.sub!(/(?<!\\)#+\z/, '') && text.rstrip!
        return false if text.empty?
        add_header(@src["level"].length, text, id)
        true
      end
      define_parser(:atx_header, ATX_HEADER_START)

      protected

      # Header IDs follow the XML 1.0 Name production (https://www.w3.org/TR/xml/#NT-Name).
      XML_NAME_START = ':A-Z_a-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u02FF\u0370-\u037D' \
                       '\u037F-\u1FFF\u200C-\u200D\u2070-\u218F\u2C00-\u2FEF\u3001-\uD7FF' \
                       '\uF900-\uFDCF\uFDF0-\uFFFD\u{10000}-\u{EFFFF}'
      XML_NAME_CHAR = XML_NAME_START + '\-\.0-9\u00B7\u0300-\u036F\u203F-\u2040'
      HEADER_ID = /[\t ]{#(?<id>[#{XML_NAME_START}][#{XML_NAME_CHAR}]*)}\z/

      # Returns header text and optional ID.
      def parse_header_contents
        text = @src["contents"]
        text.rstrip!
        id_match = HEADER_ID.match(text)
        if id_match
          id = id_match["id"]
          text = text[0...-id_match[0].length]
          text.rstrip!
        end
        [text, id]
      end

      def add_header(level, text, id)
        start_line_number = @src.current_line_number
        @src.pos += @src.matched_size
        el = new_block_el(:header, nil, nil, level: level, raw_text: text, location: start_line_number)
        add_text(text, el)
        el.attr['id'] = id if id
        @tree.children << el
      end

    end
  end
end
