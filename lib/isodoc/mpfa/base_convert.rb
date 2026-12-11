require "isodoc"
require "fileutils"

module IsoDoc
  module MPFA
    module BaseConvert
      # Section order and numbering come from the presentation XML
      # (displayorder, fmt-title); only the container heading style is
      # specific to MPFA.
      def clause_parse_title(node, div, title, out, header_class = {})
        attrs = {}
        attrs = { class: "containerhdr" } if node["container"]
        header_class = header_class.merge(attrs)
        super
      end
    end
  end
end
