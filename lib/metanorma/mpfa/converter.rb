require "asciidoctor"
require "metanorma/mpfa"
require "metanorma-standoc"
require "isodoc/mpfa/word_convert"
require_relative "section"
require "fileutils"
require_relative "cleanup"
require_relative "validate"
require_relative "log"

module Metanorma
  module MPFA
    # A {Converter} implementation that generates MPFD output, and a document
    # schema encapsulation of the document for validation
    #
    class Converter < Standoc::Converter
      XML_ROOT_TAG = "mpfd-standard".freeze
      XML_NAMESPACE = "https://www.metanorma.org/ns/mpfd".freeze

      register_for "mpfa"

      def default_publisher
        "Mandatory Provident Fund Schemes Authority"
      end

      # Standoc reads :committee:, :committee-type:, :committee_2: and so on
      def metadata_committee_types(_node)
        %w(committee)
      end

      def metadata_id(node, xml)
        xml.docidentifier { |i| i << node.attr("docnumber") }
        xml.docnumber { |i| i << node.attr("docnumber") }
      end

      def title_validate(_root)
        nil
      end

      def makexml(node)
        @draft = node.attributes.has_key?("draft")
        super
      end

      def outputs(node, ret)
        File.open("#{@filename}.xml", "w:UTF-8") { |f| f.write(ret) }
        presentation_xml_converter(node).convert("#{@filename}.xml")
        html_converter(node).convert("#{@filename}.presentation.xml", nil,
                                     false, "#{@filename}.html")
        doc_converter(node).convert("#{@filename}.presentation.xml", nil,
                                    false, "#{@filename}.doc")
        pdf_converter(node)&.convert("#{@filename}.presentation.xml", nil,
                                     false, "#{@filename}.pdf")
      end

      def style(_n, _t)
        nil
      end

      def presentation_xml_converter(node)
        IsoDoc::MPFA::PresentationXMLConvert.new(html_extract_attributes(node))
      end

      # HTML comes from the document-model engine (metanorma-core); the old
      # IsoDoc HTML converter is removed.
      def html_converter(node)
        Metanorma::Core::Isodoc.create(
          :mpfa, presxml: false, html_engine: :document,
                lang: node&.attr("language") || "en",
                script: (node && html_extract_attributes(node)[:script]) ||
                  "Latn"
        )
      end

      def doc_converter(node)
        IsoDoc::MPFA::WordConvert.new(doc_extract_attributes(node))
      end

      def pdf_converter(node)
        return if node.attr("no-pdf")

        IsoDoc::MPFA::PdfConvert.new(pdf_extract_attributes(node))
      end
    end
  end
end
