require "spec_helper"
require "metanorma-core"
require "fileutils"
require "pathname"

RSpec.describe Metanorma::MPFA::Processor do
  registry = Metanorma::Registry.instance
  registry.register(Metanorma::MPFA::Processor)

  let(:processor) { registry.find_processor(:mpfa) }

  it "registers against metanorma" do
    expect(processor).not_to be nil
  end

  it "registers output formats against metanorma" do
    expect(processor.output_formats.sort.to_s).to be_equivalent_to <<~"OUTPUT"
      [[:doc, "doc"], [:html, "html"], [:pdf, "pdf"], [:presentation, "presentation.xml"], [:rxl, "rxl"], [:xml, "xml"]]
    OUTPUT
  end

  it "registers version against metanorma" do
    expect(processor.version.to_s).to match(%r{^Metanorma::MPFA })
  end

  it "generates IsoDoc XML from a blank document" do
    input = <<~"INPUT"
      #{ASCIIDOC_BLANK_HDR}
    INPUT

    output = <<~"OUTPUT"
      <?xml version='1.0' encoding='UTF-8'?>
      <metanorma xmlns='https://www.metanorma.org/ns/standoc' type='semantic' version='#{Metanorma::MPFA::VERSION}' schema-version='v2.3.0' flavor='mpfa'>
        <bibdata type='standard'>
          <title language='en' type='main'>Document title</title>
          <contributor>
            <role type='author'/>
            <organization>
              <name>Mandatory Provident Fund Schemes Authority</name>
            </organization>
          </contributor>
          <contributor>
            <role type='publisher'/>
            <organization>
              <name>Mandatory Provident Fund Schemes Authority</name>
            </organization>
          </contributor>
          <language>en</language>
          <script>Latn</script>
          <status>
            <stage>published</stage>
          </status>
          <copyright>
            <from>#{Time.new.year}</from>
            <owner>
              <organization>
                <name>Mandatory Provident Fund Schemes Authority</name>
              </organization>
            </owner>
          </copyright>
          <ext>
            <doctype>standard</doctype>
            <flavor>mpfa</flavor>
          </ext>
        </bibdata>
        <metanorma-extension>
          <semantic-metadata>
            <stage-published>true</stage-published>
          </semantic-metadata>
          <presentation-metadata>
            <toc-heading-levels>2</toc-heading-levels>
            <html-toc-heading-levels>2</html-toc-heading-levels>
            <doc-toc-heading-levels>2</doc-toc-heading-levels>
            <pdf-toc-heading-levels>2</pdf-toc-heading-levels>
          </presentation-metadata>
        </metanorma-extension>
        <sections> </sections>
      </metanorma>
    OUTPUT

    expect(xmlpp(processor.input_to_isodoc(input, nil))).to be_equivalent_to xmlpp(output)
  end

  it "generates XML from IsoDoc XML" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="http://riboseinc.com/isoxml">
        <sections>
          <clause id="H" obligation="normative"><title>Clause</title>
            <p>Text</p>
          </clause>
        </sections>
      </mpfd-standard>
    INPUT

    processor.output(input, "test.xml", "test.xml", :xml)
    expect(File.exist?("test.xml")).to be true
  end

  it "generates HTML from IsoDoc XML" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="http://riboseinc.com/isoxml">
        <sections>
          <clause id="H" obligation="normative"><title>1.<tab/>Clause</title>
            <p>Text</p>
          </clause>
        </sections>
      </mpfd-standard>
    INPUT

    output = <<~"OUTPUT"
      <main class='main-section'>
        <button onclick='topFunction()' id='myBtn' title='Go to top'>Top</button>
        <br/>
        <div id='H'>
          <h1 id='_2b2cdc8d-4b5e-b6aa-4771-f894d28025d9'>
            <a class='anchor' href='#H'/>
            <a class='header' href='#H'>
              1
              <span class='fmt-clause-delim'>.</span>
                1.  Clause
            </a>
          </h1>
          <p>Text</p>
        </div>
      </main>
    OUTPUT

    processor.output(present(input), "test.xml", "test.html", :html)
    expect(File.exist?("test.html")).to be true
    expect(
      xmlpp(File.read("test.html", encoding: "utf-8")
        .gsub(%r{^.*<main}m, "<main")
        .gsub(%r{</main>.*}m, "</main>"))
    ).to be_equivalent_to xmlpp(output)
  end

  it "generates DOC from IsoDoc XML" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="http://riboseinc.com/isoxml">
        <sections>
          <clause id="H" obligation="normative"><title>1.<tab/>Clause</title>
            <p>Text</p>
          </clause>
        </sections>
      </mpfd-standard>
    INPUT

    output = <<~"OUTPUT"
      <div class='WordSection3'>
        <div>
          <a name='H' id='H'/>
          <h1>
            1
            <span class='fmt-clause-delim'>.</span>
            <span style='mso-tab-count:1'>&#xa0; </span>
            1.
            <span style='mso-tab-count:1'>&#xa0; </span>
            Clause
          </h1>
          <p class='MsoNormal'>Text</p>
        </div>
      </div>
    OUTPUT

    processor.output(present(input), "test.xml", "test.doc", :doc)
    expect(File.exist?("test.doc")).to be true

    expect(
      xmlpp(File.read("test.doc", encoding: "utf-8")
        .gsub(%r{^.*<div class="WordSection3"}m, %(<div class="WordSection3"))
        .gsub(%r{<div style="mso-element:footnote-list".*}m, ""))
    ).to be_equivalent_to xmlpp(output)
  end
end
