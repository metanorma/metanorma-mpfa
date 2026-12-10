# frozen_string_literal: true

require "spec_helper"
require "metanorma/core/document_html_converter"

RSpec.describe "MPFA through the document HTML engine" do
  let(:presxml) do
    input = <<~INPUT
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :novalid:
      :no-isobib:

      [[scope]]
      == Scope

      MPFA scope paragraph.
    INPUT
    xml = Asciidoctor.convert(input, backend: :mpfa, header_footer: true)
    IsoDoc::MPFA::PresentationXMLConvert.new({})
      .convert("test", xml, true)
  end

  it "registers the MPFA document model with metanorma-core" do
    expect(Metanorma::Core::Flavors.model_root_class_for(:mpfa))
      .to eq(Metanorma::MPFA::Document::Root)
  end

  it "renders an MPFA document with the MPFA theme" do
    html = Metanorma::Core::DocumentHtmlConverter.new(:mpfa)
      .convert("test", presxml, true)
    expect(html).to include("MPFA scope paragraph.")
    expect(html).to include("#301907")
  end
end
