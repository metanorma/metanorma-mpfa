require "spec_helper"
require "fileutils"

RSpec.describe Metanorma::MPFA do
  it "has a version number" do
    expect(Metanorma::MPFA::VERSION).not_to be nil
  end

  it "processes a blank document" do
    input = <<~"INPUT"
      #{ASCIIDOC_BLANK_HDR}
    INPUT

    output = xmlpp(<<~"OUTPUT")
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

    expect(xmlpp(Asciidoctor.convert(input, backend: :mpfa, header_footer: true))).to be_equivalent_to output
  end

  it "converts a blank document" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :novalid:
    INPUT

    output = xmlpp(<<~"OUTPUT")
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

    expect(xmlpp(Asciidoctor.convert(input, backend: :mpfa, header_footer: true))).to be_equivalent_to output
    expect(File.exist?("test.html")).to be true
    expect(File.exist?("test.pdf")).to be true
    expect(File.exist?("test.doc")).to be true
  end

  it "processes default metadata" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :novalid:
      :docnumber: 1000
      :doctype: standard
      :edition: 2
      :revdate: 2000-01-01
      :draft: 3.4
      :committee: TC
      :committee-number: 1
      :committee-type: A
      :committee_2: TC2
      :committee-number_2: 2
      :committee-type_2: B
      :committee_3: TC3
      :committee-number_3: 2
      :committee-type_3: C
      :subcommittee: SC
      :subcommittee-number: 2
      :subcommittee-type: B
      :copyright-year: 2001
      :status: working-draft
      :iteration: 3
      :language: en
      :title: Main Title
      :security: Client Confidential
    INPUT

    output = xmlpp(<<~"OUTPUT")
      <?xml version='1.0' encoding='UTF-8'?>
      <metanorma xmlns='https://www.metanorma.org/ns/standoc' type='semantic' version='#{Metanorma::MPFA::VERSION}' schema-version='v2.3.0' flavor='mpfa'>
        <bibdata type='standard'>
          <title language='en' type='main'>Main Title</title>
          <docidentifier>1000</docidentifier>
          <docnumber>1000</docnumber>
          <docnumber>1000</docnumber>
          <date type='updated'>
            <on>2000-01-01</on>
          </date>
          <contributor>
            <role type='author'/>
            <organization>
              <name>Mandatory Provident Fund Schemes Authority</name>
            </organization>
          </contributor>
          <contributor>
            <role type='author'>
              <description>committee</description>
            </role>
            <organization>
              <name>Mandatory Provident Fund Schemes Authority</name>
              <subdivision type='Committee' subtype='A'>
                <name>TC</name>
                <identifier>A 1</identifier>
                <identifier type='full'>A 1</identifier>
              </subdivision>
            </organization>
          </contributor>
          <contributor>
            <role type='author'>
              <description>committee</description>
            </role>
            <organization>
              <name>Mandatory Provident Fund Schemes Authority</name>
              <subdivision type='Committee' subtype='B'>
                <name>TC2</name>
                <identifier>B 2</identifier>
                <identifier type='full'>B 2</identifier>
              </subdivision>
            </organization>
          </contributor>
          <contributor>
            <role type='author'>
              <description>committee</description>
            </role>
            <organization>
              <name>Mandatory Provident Fund Schemes Authority</name>
              <subdivision type='Committee' subtype='C'>
                <name>TC3</name>
                <identifier>C 2</identifier>
                <identifier type='full'>C 2</identifier>
              </subdivision>
            </organization>
          </contributor>
          <contributor>
            <role type='publisher'/>
            <organization>
              <name>Mandatory Provident Fund Schemes Authority</name>
            </organization>
          </contributor>
          <edition>2</edition>
          <version>3.4</version>
          <language>en</language>
          <script>Latn</script>
          <status>
            <stage>working-draft</stage>
            <iteration>3</iteration>
          </status>
          <copyright>
            <from>2001</from>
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
            <stage-published>false</stage-published>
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

    expect(xmlpp(Asciidoctor
      .convert(input, backend: :mpfa, header_footer: true)))
      .to be_equivalent_to output
  end

  it "processes metadata, working draft" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :novalid:
      :docnumber: 1000
      :status: working-draft
      :language: en
      :title: Main Title
    INPUT

    output = xmlpp(<<~"OUTPUT")
      <?xml version='1.0' encoding='UTF-8'?>
      <metanorma xmlns='https://www.metanorma.org/ns/standoc' type='semantic' version='#{Metanorma::MPFA::VERSION}' schema-version='v2.3.0' flavor='mpfa'>
        <bibdata type='standard'>
          <title language='en' type='main'>Main Title</title>
          <docidentifier>1000</docidentifier>
          <docnumber>1000</docnumber>
          <docnumber>1000</docnumber>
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
            <stage>working-draft</stage>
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
            <stage-published>false</stage-published>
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

    expect(xmlpp(Asciidoctor
      .convert(input, backend: :mpfa, header_footer: true)))
      .to be_equivalent_to output
  end

  it "strips inline header" do
    input = <<~"INPUT"
      #{ASCIIDOC_BLANK_HDR}
      This is a preamble

      == Section 1
    INPUT

    output = xmlpp(<<~"OUTPUT")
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
        <preface>
          <foreword id='_' obligation='informative'>
            <title id='_'>Foreword</title>
            <p id='_'>This is a preamble</p>
          </foreword>
        </preface>
        <sections>
          <clause id='_' obligation='normative'>
            <title id='_'>Section 1</title>
          </clause>
        </sections>
      </metanorma>
    OUTPUT

    expect(xmlpp(strip_guid(Asciidoctor.convert(input, backend: :mpfa, header_footer: true))))
      .to be_equivalent_to output
  end

  it "uses default fonts" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :novalid:
      :no-pdf:
    INPUT

    system "rm -f test.html"
    Asciidoctor.convert(input, backend: :mpfa, header_footer: true)

    html = File.read("test.html", encoding: "utf-8")
    expect(html).to match(%r[\bpre[^{]+\{[^}]+font-family: "Space Mono", monospace;]m)
    expect(html).to match(%r[ div[^{]+\{[^}]+font-family: "Titillium Web", sans-serif;]m)
    expect(html).to match(%r[h1, h2, h3, h4, h5, h6 \{[^}]+font-family: "Titillium Web", sans-serif;]m)
  end

  it "uses Chinese fonts" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :novalid:
      :script: Hans
      :no-pdf:
    INPUT

    system "rm -f test.html"
    Asciidoctor.convert(input, backend: :mpfa, header_footer: true)

    html = File.read("test.html", encoding: "utf-8")
    expect(html).to match(%r[\bpre[^{]+\{[^}]+font-family: "Space Mono", monospace;]m)
    expect(html).to match(%r[ div[^{]+\{[^}]+font-family: "Source Han Sans", serif;]m)
    expect(html).to match(%r[h1, h2, h3, h4, h5, h6 \{[^}]+font-family: "Source Han Sans", sans-serif;]m)
  end

  it "uses specified fonts" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :novalid:
      :script: Hans
      :body-font: Zapf Chancery
      :header-font: Comic Sans
      :monospace-font: Andale Mono
      :no-pdf:
    INPUT

    system "rm -f test.html"
    Asciidoctor.convert(input, backend: :mpfa, header_footer: true)

    html = File.read("test.html", encoding: "utf-8")
    expect(html).to match(%r[\bpre[^{]+\{[^{]+font-family: "Andale Mono";]m)
    expect(html).to match(%r[ div[^{]+\{[^}]+font-family: "Zapf Chancery";]m)
    expect(html).to match(%r[h1, h2, h3, h4, h5, h6 \{[^}]+font-family: "Comic Sans";]m)
  end

  it "processes inline_quoted formatting" do
    input = <<~"INPUT"
      #{ASCIIDOC_BLANK_HDR}
      _emphasis_
      *strong*
      `monospace`
      "double quote"
      'single quote'
      super^script^
      sub~script~
      stem:[a_90]
      stem:[<mml:math><mml:msub xmlns:mml="http://www.w3.org/1998/Math/MathML" xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math"> <mml:mrow> <mml:mrow> <mml:mi mathvariant="bold-italic">F</mml:mi> </mml:mrow> </mml:mrow> <mml:mrow> <mml:mrow> <mml:mi mathvariant="bold-italic">&#x391;</mml:mi> </mml:mrow> </mml:mrow> </mml:msub> </mml:math>]
      [keyword]#keyword#
      [strike]#strike#
      [smallcap]#smallcap#
    INPUT

    output = xmlpp(<<~"OUTPUT")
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
        <sections>
          <p id='_'>
            <em>emphasis</em>
            <strong>strong</strong>
            <tt>monospace</tt>
             “double quote” ‘single quote’ super
            <sup>script</sup>
             sub
            <sub>script</sub>
            <stem block='false' type='MathML'>
              <math xmlns='http://www.w3.org/1998/Math/MathML' displaystyle='false'>
                <msub>
                  <mi>a</mi>
                  <mn>90</mn>
                </msub>
              </math>
              <asciimath>a_90</asciimath>
            </stem>
            <stem block='false' type='MathML'>
              <math xmlns='http://www.w3.org/1998/Math/MathML'>
                <msub>
                  <mrow>
                    <mrow>
                      <mi mathvariant='bold-italic'>F</mi>
                    </mrow>
                  </mrow>
                  <mrow>
                    <mrow>
                      <mi mathvariant='bold-italic'>Α</mi>
                    </mrow>
                  </mrow>
                </msub>
              </math>
            </stem>
            <keyword>keyword</keyword>
            <strike>strike</strike>
            <smallcap>smallcap</smallcap>
          </p>
        </sections>
      </metanorma>
    OUTPUT

    expect(xmlpp(strip_guid(Asciidoctor.convert(input, backend: :mpfa, header_footer: true))))
      .to be_equivalent_to output
  end

  it "processes guidance sections" do
    options = [backend: :mpfa, header_footer: true]
    expect(xmlpp(strip_guid(Asciidoctor.convert(<<~"INPUT", *options)))).to be_equivalent_to xmlpp(<<~"OUTPUT")
      #{ASCIIDOC_BLANK_HDR}

      == Section
      Section

      Text

      [.guidance]
      == Guidance
      Guidance
    INPUT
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
        <sections>
          <clause id='_' obligation='normative'>
            <title id='_'>Section</title>
            <p id='_'>Section</p>
            <p id='_'>Text</p>
            <clause id='_' guidance='true' obligation='normative'>
              <title id='_'>Guidance</title>
              <p id='_'>Guidance</p>
            </clause>
          </clause>
        </sections>
      </metanorma>
    OUTPUT
  end

  it "processes sections #1" do
    options = [backend: :mpfa, header_footer: true]
    expect(xmlpp(strip_guid(Asciidoctor.convert(<<~"INPUT", *options)))).to be_equivalent_to xmlpp(<<~"OUTPUT")
      #{ASCIIDOC_BLANK_HDR}

      Foreword

      == Introduction
      Introduction

      == Glossary
      === Subglossary
      ==== Term
      Definition

      == Symbols
      x:: y

      [preface]
      == Prefatory

      == Acknowledgements

      == Clause
      === Introduction
      Clause Introduction

      === Section
      Section

      [.guidance]
      === Guidance
      Guidance

      [.container]
      === Container
      Container

      [appendix]
      == Appendix 1
      Appendix

      == Bibliography
      === Subbibliography
      bibliography

    INPUT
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
        <preface>
          <foreword id='_' obligation='informative'>
            <title id='_'>Foreword</title>
            <p id='_'>Foreword</p>
          </foreword>
          <introduction id='_' obligation='informative'>
            <title id='_'>Introduction</title>
            <p id='_'>Introduction</p>
          </introduction>
          <clause id='_' obligation='normative' type='terms'>
            <title id='_'>Glossary</title>
            <terms id='_' obligation='normative'>
              <title id='_'>Subglossary</title>
              <term id='_' anchor='term-Term'>
                <preferred>
                  <expression>
                    <name>Term</name>
                  </expression>
                </preferred>
                <definition id='_'>
                  <verbal-definition id='_'>
                    <p id='_'>Definition</p>
                  </verbal-definition>
                </definition>
              </term>
            </terms>
          </clause>
          <clause id='_' obligation='informative'>
            <title id='_'>Prefatory</title>
          </clause>
        </preface>
        <sections>
          <definitions id='_' type='symbols' obligation='normative'>
            <title id='_'>Symbols</title>
            <dl id='_'>
              <dt anchor='symbol-x' id='_'>x</dt>
              <dd id='_'>
                <p id='_'>y</p>
              </dd>
            </dl>
          </definitions>
          <clause id='_' obligation='normative'>
            <title id='_'>Acknowledgements</title>
          </clause>
          <clause id='_' obligation='normative'>
            <title id='_'>Clause</title>
            <clause id='_' obligation='normative'>
              <title id='_'>Introduction</title>
              <p id='_'>Clause Introduction</p>
            </clause>
            <clause id='_' obligation='normative'>
              <title id='_'>Section</title>
              <p id='_'>Section</p>
              <clause id='_' guidance='true' obligation='normative'>
                <title id='_'>Guidance</title>
                <p id='_'>Guidance</p>
              </clause>
            </clause>
            <clause id='_' container='true' obligation='normative'>
              <title id='_'>Container</title>
              <p id='_'>Container</p>
            </clause>
          </clause>
        </sections>
        <annex id='_' obligation='normative'>
          <title id='_'>Appendix 1</title>
          <p id='_'>Appendix</p>
        </annex>
        <bibliography>
          <clause id='_' obligation='informative'>
            <title id='_'>Bibliography</title>
            <references id='_' normative='false' obligation='informative'>
              <title id='_'>Subbibliography</title>
              <p id='_'>bibliography</p>
            </references>
          </clause>
        </bibliography>
      </metanorma>
    OUTPUT
  end

  it "processes sections #2" do
    options = [backend: :mpfa, header_footer: true]
    expect(xmlpp(strip_guid(Asciidoctor.convert(<<~"INPUT", *options)))).to be_equivalent_to xmlpp(<<~"OUTPUT")
      #{ASCIIDOC_BLANK_HDR}

      Foreword

      == Introduction
      Introduction

      == Glossary
      === Term
      Definition

      [preface]
      == Prefatory

      == Bibliography
      bibliography

    INPUT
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
        <preface>
          <foreword id='_' obligation='informative'>
            <title id='_'>Foreword</title>
            <p id='_'>Foreword</p>
          </foreword>
          <introduction id='_' obligation='informative'>
            <title id='_'>Introduction</title>
            <p id='_'>Introduction</p>
          </introduction>
          <terms id='_' obligation='normative'>
            <title id='_'>Glossary</title>
            <term id='_' anchor='term-Term'>
              <preferred>
                <expression>
                  <name>Term</name>
                </expression>
              </preferred>
              <definition id='_'>
                <verbal-definition id='_'>
                  <p id='_'>Definition</p>
                </verbal-definition>
              </definition>
            </term>
          </terms>
          <clause id='_' obligation='informative'>
            <title id='_'>Prefatory</title>
          </clause>
        </preface>
        <sections> </sections>
        <bibliography>
          <references id='_' normative='false' obligation='informative'>
            <title id='_'>Bibliography</title>
            <p id='_'>bibliography</p>
          </references>
        </bibliography>
      </metanorma>
    OUTPUT
  end
end
