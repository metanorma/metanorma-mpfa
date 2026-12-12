# frozen_string_literal: true

require "spec_helper"

RSpec.describe "MPFA with metanorma-standoc 3.5" do
  it "compiles AsciiDoc to presentation XML and legacy HTML" do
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
    presxml = IsoDoc::MPFA::PresentationXMLConvert.new({})
      .convert("test", xml, true)
    expect(presxml).to include('flavor="mpfa"')
    html = Metanorma::Core::Isodoc.create(
      :mpfa, presxml: false, html_engine: :document, lang: "en", script: "Latn"
    ).convert("test", presxml, true)
    expect(html).to include("MPFA scope paragraph.")
  end
end
