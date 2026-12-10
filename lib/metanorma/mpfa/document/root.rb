# frozen_string_literal: true

require "metanorma/standoc"

module Metanorma
  module MPFA
    module Document
      # MPFA documents follow the standoc schema. A class of their own
      # lets the flavor table tell them apart from other standoc
      # documents, so the MPFA theme is used.
      # MPFA moves the glossary (a <terms> section) into the preface,
      # which the standoc preface does not carry.
      class Preface < Metanorma::Standoc::Document::Sections::Preface
        attribute :terms, Metanorma::Standoc::Document::Sections::TermsSection

        xml do
          map_element "terms", to: :terms
        end
      end

      class Root < Lutaml::Model::Serializable
        include Metanorma::Standoc::Document::RootAttributes

        attribute :bibdata,
                  Metanorma::Standoc::Document::Metadata::StandardBibData
        attribute :preface, Preface
        attribute :sections, Metanorma::Standoc::Document::Sections::Sections
        attribute :annex, Metanorma::Standoc::Document::Sections::AnnexSection,
                  collection: true
        attribute :misccontainer,
                  Metanorma::Standoc::Document::Sections::MiscContainer

        xml do
          element "metanorma"
          namespace Metanorma::Standoc::Document::Namespace

          Metanorma::Standoc::Document::RootXmlMapping.apply(self)

          map_element "misc-container", to: :misccontainer
        end
      end
    end
  end
end
