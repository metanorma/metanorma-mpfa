require "metanorma-standoc"

module Metanorma
  module MPFA
    class Validate < Standoc::Validate
      DOCTYPES = %w(policy-and-procedures best-practices supporting-document
                    report legal directives proposal standard).freeze
      STAGES = %w(proposal working-draft committee-draft draft-standard
                  final-draft published withdrawn).freeze

      def content_validate(doc)
        super
        bibdata_validate(doc.root)
      end

      def bibdata_validate(doc)
        doctype_validate(doc)
        stage_validate(doc)
      end

      def doctype_validate(xmldoc)
        doctype = xmldoc&.at("//bibdata/ext/doctype")&.text
        DOCTYPES.include?(doctype) or
          @log.add("MPFA_1", nil, params: [doctype])
      end

      def stage_validate(xmldoc)
        stage = xmldoc&.at("//bibdata/status/stage")&.text
        STAGES.include?(stage) or
          @log.add("MPFA_2", nil, params: [stage])
      end

      # The flavor schema (mpfd.rng) predates the current document model;
      # validate against the standoc schema it is based on.
      def schema_location
        File.join(File.dirname(Standoc::Validate.instance_method(:validate)
          .source_location.first), schema_file)
      end
    end
  end
end
