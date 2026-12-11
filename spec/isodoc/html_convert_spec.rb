require "spec_helper"

logoloc = File.expand_path(File.join(File.dirname(__FILE__), "..", "..", "lib",
                                     "isodoc", "mpfa", "html"))

RSpec.describe IsoDoc::MPFA do
  it "processes default metadata" do
    csdc = IsoDoc::MPFA::HtmlConvert.new({})
    input = <<~"INPUT"
      <mpfd-standard xmlns="https://open.ribose.com/standards/rsd">
      <bibdata type="standard">
        <title language="en" format="plain">Main Title</title>
        <docidentifier>1000</docidentifier>
        <docnumber>1000</docnumber>
        <contributor>
          <role type="author"/>
          <organization>
            <name>Ribose</name>
          </organization>
        </contributor>
        <contributor>
          <role type="publisher"/>
          <organization>
            <name>Ribose</name>
          </organization>
        </contributor>
        <language>en</language>
        <script>Latn</script>
        <edition>2</edition>
        <version>
        <revision-date>2000-01-01</revision-date>
        <draft>3.4</draft>
      </version>
        <status><stage>published</stage></status>
        <copyright>
          <from>2001</from>
          <owner>
            <organization>
              <name>Ribose</name>
            </organization>
          </owner>
        </copyright>
        <ext>
        <doctype>standard</doctype>
        <editorialgroup>
          <committee type="A">TC</committee>
        </editorialgroup>
        <security>Client Confidential</security>
        </ext>
      </bibdata>
      <sections/>
      </mpfd-standard>
    INPUT

    output = <<~"OUTPUT"
      {:accesseddate=>"XXX",
      :adapteddate=>"XXX",
      :announceddate=>"XXX",
      :circulateddate=>"XXX",
      :confirmeddate=>"XXX",
      :copieddate=>"XXX",
      :correcteddate=>"XXX",
      :createddate=>"XXX",
      :docnumber=>"1000",
      :docnumeric=>"1000",
      :doctitle=>"Main Title",
      :doctype=>"Standard",
      :docyear=>"2001",
      :draft=>"3.4",
      :draftinfo=>" (draft 3.4, 2000-01-01)",
      :edition=>"2",
      :implementeddate=>"XXX",
      :issueddate=>"XXX",
      :lang=>"en",
      :logo=>"#{logoloc}/mpfa-logo-no-text@4x.png",
      :obsoleteddate=>"XXX",
      :publisheddate=>"XXX",
      :publisher=>"Ribose",
      :receiveddate=>"XXX",
      :revdate=>"2000-01-01",
      :revdate_monthyear=>"1 January 2000",
      :script=>"Latn",
      :stable_untildate=>"XXX",
      :stage=>"Published",
      :stage_display=>"Published",
      :transmitteddate=>"XXX",
      :unchangeddate=>"XXX",
      :unpublished=>false,
      :updateddate=>"XXX",
      :vote_endeddate=>"XXX",
      :vote_starteddate=>"XXX"}
    OUTPUT

    docxml, = csdc.convert_init(input, "test", true)
    expect(htmlencode(metadata(csdc.info(docxml, nil).except(:bibdata)).to_s)
      .gsub(/, :/, ",\n:")).to be_equivalent_to output
  end

  it "processes pre" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="https://open.ribose.com/standards/rsd">
      <preface><foreword>
      <pre>ABC</pre>
      </foreword></preface>
      </mpfd-standard>
    INPUT

    output = xmlpp(<<~"OUTPUT")
      <body lang='en'>
        <div class='title-section'>
          <p> </p>
        </div>
        <br/>
        <div class='prefatory-section'>
          <p> </p>
        </div>
        <br/>
        <div class='main-section'>
          <br/>
          <div id='_c1225355-8d33-19c6-3887-a79d733035dd' class='TOC'>
            <h1 class='IntroTitle'>Table of contents</h1>
          </div>
          <br/>
          <div id='_11b92216-948b-2399-faee-3508be992a8f'>
            <h1 class='ForewordTitle'>Foreword</h1>
            <pre>ABC</pre>
          </div>
        </div>
      </body>
    OUTPUT

    expect(xmlpp(IsoDoc::MPFA::HtmlConvert.new({})
      .convert("test", present(input), true)
      .gsub(%r{^.*<body}m, "<body")
      .gsub(%r{</body>.*}m, "</body>"))).to be_equivalent_to output
  end

  it "processes keyword" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="https://open.ribose.com/standards/rsd">
      <preface><foreword>
      <keyword>ABC</keyword>
      </foreword></preface>
      </mpfd-standard>
    INPUT

    output = xmlpp(<<~"OUTPUT")
      <body lang='en'>
        <div class='title-section'>
          <p> </p>
        </div>
        <br/>
        <div class='prefatory-section'>
          <p> </p>
        </div>
        <br/>
        <div class='main-section'>
          <br/>
          <div id='_c1225355-8d33-19c6-3887-a79d733035dd' class='TOC'>
            <h1 class='IntroTitle'>Table of contents</h1>
          </div>
          <br/>
          <div id='_11b92216-948b-2399-faee-3508be992a8f'>
            <h1 class='ForewordTitle'>Foreword</h1>
            <span class='keyword'>ABC</span>
          </div>
        </div>
      </body>
    OUTPUT

    expect(xmlpp(IsoDoc::MPFA::HtmlConvert.new({})
      .convert("test", present(input), true)
      .gsub(%r{^.*<body}m, "<body")
      .gsub(%r{</body>.*}m, "</body>"))).to be_equivalent_to output
  end

  it "processes section names" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="http://riboseinc.com/isoxml">
        <preface>
          <abstract obligation="informative">
            <title>Summary</title>
            <p id="AA">This is an abstract</p>
          </abstract>
          <foreword obligation="informative">
            <title>Foreword</title>
            <p id="A">This is a preamble</p>
          </foreword>
          <introduction id="B" obligation="informative">
            <title>Introduction</title>
            <clause id="C" inline-header="false" obligation="informative">
            <title>Introduction Subsection</title>
          </clause>
         </introduction>
          <clause id="H" obligation="normative"><title>Terms, Definitions, Symbols and Abbreviated Terms</title><terms id="I" obligation="normative">
           <title>Normal Terms</title>
           <term id="J">
           <preferred><expression><name>Term2</name></expression></preferred>
         </term>
         </terms>
         <definitions id="K">
           <dl>
           <dt>Symbol</dt>
           <dd>Definition</dd>
           </dl>
         </definitions>
         </clause>
        </preface>
       <sections>
       <clause id="D" obligation="normative" type="scope">
         <title>Scope</title>
         <p id="E">Text</p>
       </clause>

       <definitions id="L">
         <dl>
         <dt>Symbol</dt>
         <dd>Definition</dd>
         </dl>
       </definitions>
       <clause id="M" inline-header="false" obligation="normative"><title>Clause 4</title><clause id="N" inline-header="false" obligation="normative">
         <title>Introduction</title>
       </clause>
       <clause id="O" inline-header="false" obligation="normative">
         <title>Clause 4.2</title>
       </clause></clause>

       </sections>
       <annex id="P" inline-header="false" obligation="normative">
         <title>Annex</title>
         <clause id="Q" inline-header="false" obligation="normative">
         <title>Annex A.1</title>
         <clause id="Q1" inline-header="false" obligation="normative">
         <title>Annex A.1a</title>
         </clause>
       </clause>
       <references id="R" obligation="informative" normative="true">
         <title>Normative References</title>
       </references><clause id="S" obligation="informative">
         <title>Bibliography</title>
         <references id="T" obligation="informative" normative="false">
         <title>Bibliography Subsection</title>
       </references>
       </clause>
       </annex>
      </mpfd-standard>
    INPUT

    presxml = <<~OUTPUT
      <?xml version='1.0'?>
      <mpfd-standard xmlns='http://riboseinc.com/isoxml' type='presentation'>
        <preface>
          <clause type='toc' id='_a7d017b4-3644-d3ae-36fd-39d4c02b30e0' displayorder='1'>
            <fmt-title depth='1' id='_85ad1418-867e-15df-3a2c-6140fa74607c'>Table of contents</fmt-title>
          </clause>
          <abstract obligation='informative' id='_595788d6-1ebe-4a99-de8c-3398a56bc1d3' displayorder='2'>
            <title id='_0289b123-e1b1-4b0c-6854-34b49b33ad52'>Summary</title>
            <fmt-title depth='1' id='_5c8a422f-f3cf-dcd9-463a-066cc33e329d'>
              <semx element='title' source='_0289b123-e1b1-4b0c-6854-34b49b33ad52'>Summary</semx>
            </fmt-title>
            <p id='AA' semx-id='AA'>This is an abstract</p>
          </abstract>
          <foreword obligation='informative' id='_6c511df2-990f-6192-72bc-fc9d5afaf86c' displayorder='3'>
            <title id='_a66dd18c-defb-b0cf-b42d-b41813fd8cbc'>Foreword</title>
            <fmt-title depth='1' id='_e7036e50-d98a-2ad3-fc89-67aa51efedba'>
              <semx element='title' source='_a66dd18c-defb-b0cf-b42d-b41813fd8cbc'>Foreword</semx>
            </fmt-title>
            <p id='A' semx-id='A'>This is a preamble</p>
          </foreword>
          <introduction id='B' obligation='informative' semx-id='B' displayorder='4'>
            <title id='_258c611f-d282-1044-4da0-0588f46fe69c'>Introduction</title>
            <fmt-title depth='1' id='_fb91253f-450d-b0d4-2322-62359bd31a0f'>
              <semx element='title' source='_258c611f-d282-1044-4da0-0588f46fe69c'>Introduction</semx>
            </fmt-title>
            <clause id='C' inline-header='false' obligation='informative' semx-id='C'>
              <title id='_f75a3a98-532a-078b-94b7-8e1135214db9'>Introduction Subsection</title>
              <fmt-title depth='2' id='_4057c7b8-b644-2683-de40-3dbd6522d8aa'>
                <semx element='title' source='_f75a3a98-532a-078b-94b7-8e1135214db9'>Introduction Subsection</semx>
              </fmt-title>
            </clause>
          </introduction>
          <clause id='H' obligation='normative' semx-id='H' displayorder='5'>
            <title id='_65160bba-0746-3fe1-3557-ab97e38cf44a'>Terms, Definitions, Symbols and Abbreviated Terms</title>
            <fmt-title depth='1' id='_c3a22e55-817b-a5a8-c0ec-d5f7cf7debe5'>
              <semx element='title' source='_65160bba-0746-3fe1-3557-ab97e38cf44a'>Terms, Definitions, Symbols and Abbreviated Terms</semx>
            </fmt-title>
            <terms id='I' obligation='normative' semx-id='I'>
              <title id='_c969256a-e876-b7c2-c45b-2f2999843671'>Normal Terms</title>
              <fmt-title depth='2' id='_4fdb2155-3839-7ac2-56b2-cb512ee69616'>
                <semx element='title' source='_c969256a-e876-b7c2-c45b-2f2999843671'>Normal Terms</semx>
              </fmt-title>
              <term id='J' semx-id='J'>
                <preferred id='_ae40fda5-b589-5d6d-e763-64758e0b9ec0'>
                  <expression>
                    <name id='_001b899b-66db-5cfa-b155-3798b56dbbf7'>Term2</name>
                  </expression>
                </preferred>
                <fmt-preferred>
                  <p>
                    <semx element='preferred' source='_ae40fda5-b589-5d6d-e763-64758e0b9ec0'>
                      <strong>
                        <semx element='expression/name' source='_001b899b-66db-5cfa-b155-3798b56dbbf7'>Term2</semx>
                      </strong>
                    </semx>
                  </p>
                </fmt-preferred>
              </term>
            </terms>
            <definitions id='K' semx-id='K'>
              <title id='_d4d969d1-a4c9-edaf-f7c8-6026bf1df46e'>Symbols</title>
              <fmt-title depth='2' id='_851895b8-7073-d3ba-26de-b3e9487a10d8'>
                <semx element='title' source='_d4d969d1-a4c9-edaf-f7c8-6026bf1df46e'>Symbols</semx>
              </fmt-title>
              <dl>
                <dt>Symbol</dt>
                <dd>Definition</dd>
              </dl>
            </definitions>
          </clause>
        </preface>
        <sections>
          <clause id='D' obligation='normative' type='scope' semx-id='D' displayorder='6'>
            <title id='_82f1c297-c673-5b3c-cbcb-92d5375c065b'>Scope</title>
            <fmt-title depth='1' id='_04f7f8c0-e6b6-1d15-0dac-8a240cd3f37b'>
              <span class='fmt-caption-label'>
                1
                <span class='fmt-clause-delim'>.</span>
              </span>
              <span class='fmt-caption-delim'>
                <tab/>
              </span>
              <semx element='title' source='_82f1c297-c673-5b3c-cbcb-92d5375c065b'>Scope</semx>
            </fmt-title>
            <fmt-xref-label>Paragraph 1</fmt-xref-label>
            <p id='E' semx-id='E'>Text</p>
          </clause>
          <definitions id='L' semx-id='L' displayorder='7'>
            <title id='_d0ca4777-1b49-37a5-4301-2b798937fcb7'>Symbols</title>
            <fmt-title depth='1' id='_84294ad0-f9df-53b4-f43a-8c42ea61d19c'>
              <semx element='title' source='_d0ca4777-1b49-37a5-4301-2b798937fcb7'>Symbols</semx>
            </fmt-title>
            <dl>
              <dt>Symbol</dt>
              <dd>Definition</dd>
            </dl>
          </definitions>
          <clause id='M' inline-header='false' obligation='normative' semx-id='M' displayorder='8'>
            <title id='_c8c8eeef-4989-7af0-7a99-4e70c331b945'>Clause 4</title>
            <fmt-title depth='1' id='_de12ad1b-3c57-9137-6911-5e67655d871a'>
              <span class='fmt-caption-label'>
                2
                <span class='fmt-clause-delim'>.</span>
              </span>
              <span class='fmt-caption-delim'>
                <tab/>
              </span>
              <semx element='title' source='_c8c8eeef-4989-7af0-7a99-4e70c331b945'>Clause 4</semx>
            </fmt-title>
            <fmt-xref-label>Paragraph 2</fmt-xref-label>
            <clause id='N' inline-header='false' obligation='normative' semx-id='N'>
              <title id='_0e478842-f98a-4870-a16c-db9f4daae526'>Introduction</title>
              <fmt-title depth='2' id='_baf2b2ff-5b8e-969b-4d15-90adc4b81989'>
                <span class='fmt-caption-label'>
                  2.1
                  <span class='fmt-clause-delim'>.</span>
                </span>
                <span class='fmt-caption-delim'>
                  <tab/>
                </span>
                <semx element='title' source='_0e478842-f98a-4870-a16c-db9f4daae526'>Introduction</semx>
              </fmt-title>
              <fmt-xref-label>Paragraph 2.1</fmt-xref-label>
            </clause>
            <clause id='O' inline-header='false' obligation='normative' semx-id='O'>
              <title id='_1ca5f914-4a7b-3e50-b21c-cf4daa141f06'>Clause 4.2</title>
              <fmt-title depth='2' id='_e348c21f-d4e1-6803-d71a-484e369e838d'>
                <span class='fmt-caption-label'>
                  2.2
                  <span class='fmt-clause-delim'>.</span>
                </span>
                <span class='fmt-caption-delim'>
                  <tab/>
                </span>
                <semx element='title' source='_1ca5f914-4a7b-3e50-b21c-cf4daa141f06'>Clause 4.2</semx>
              </fmt-title>
              <fmt-xref-label>Paragraph 2.2</fmt-xref-label>
            </clause>
          </clause>
        </sections>
        <annex id='P' inline-header='false' obligation='normative' semx-id='P' autonum='A' displayorder='9'>
          <title id='_3b5d8f55-29e9-88f2-ccd3-e8c15b128dd5'>Annex</title>
          <fmt-title id='_f7dc14aa-4ab7-6819-225a-f1612cb80875'>
            <span class='fmt-caption-label'>
              <strong>Appendix A</strong>
            </span>
            <span class='fmt-caption-delim'>
              <br/>
              <br/>
            </span>
            <semx element='title' source='_3b5d8f55-29e9-88f2-ccd3-e8c15b128dd5'>
              <strong>Annex</strong>
            </semx>
          </fmt-title>
          <fmt-xref-label>Appendix A</fmt-xref-label>
          <variant-title type='toc'>
            <span class='fmt-caption-label'>Appendix A</span>
            <span class='fmt-caption-delim'>
              <tab/>
            </span>
            <semx element='title' source='_3b5d8f55-29e9-88f2-ccd3-e8c15b128dd5'>Annex</semx>
          </variant-title>
          <clause id='Q' inline-header='false' obligation='normative' semx-id='Q'>
            <title id='_82bd75ff-a1d9-11ab-2dd1-35a0a48a8604'>Annex A.1</title>
            <fmt-title depth='2' id='_85a391ea-7f60-6f66-896b-4d8c721a3ad2'>
              <span class='fmt-caption-label'>
                A.1
                <span class='fmt-clause-delim'>.</span>
              </span>
              <span class='fmt-caption-delim'>
                <tab/>
              </span>
              <semx element='title' source='_82bd75ff-a1d9-11ab-2dd1-35a0a48a8604'>Annex A.1</semx>
            </fmt-title>
            <fmt-xref-label>Appendix A.1</fmt-xref-label>
            <clause id='Q1' inline-header='false' obligation='normative' semx-id='Q1'>
              <title id='_65fc6fe1-4280-7c60-ec3e-c018c9648948'>Annex A.1a</title>
              <fmt-title depth='3' id='_af591fca-f87d-9e4b-1831-bf328e873b02'>
                <span class='fmt-caption-label'>
                  A.1.1
                  <span class='fmt-clause-delim'>.</span>
                </span>
                <span class='fmt-caption-delim'>
                  <tab/>
                </span>
                <semx element='title' source='_65fc6fe1-4280-7c60-ec3e-c018c9648948'>Annex A.1a</semx>
              </fmt-title>
              <fmt-xref-label>Appendix A.1.1</fmt-xref-label>
            </clause>
          </clause>
          <references id='R' obligation='informative' normative='true' semx-id='R'>
            <title id='_e8bef54f-ba59-7a2e-7cdf-bb9d5697915c'>Normative References</title>
            <fmt-title depth='2' id='_741031ea-c2e7-6fd1-f9bd-d5e660cc6a23'>
              <span class='fmt-caption-label'>
                A.2
                <span class='fmt-clause-delim'>.</span>
              </span>
              <span class='fmt-caption-delim'>
                <tab/>
              </span>
              <semx element='title' source='_e8bef54f-ba59-7a2e-7cdf-bb9d5697915c'>Normative References</semx>
            </fmt-title>
            <fmt-xref-label>Appendix A.2</fmt-xref-label>
          </references>
          <clause id='S' obligation='informative' semx-id='S'>
            <title id='_95bac97e-a643-5082-5edf-b770370857c5'>Bibliography</title>
            <fmt-title depth='2' id='_72c74962-c186-53c5-4647-2e94217d0cb4'>
              <span class='fmt-caption-label'>
                A.3
                <span class='fmt-clause-delim'>.</span>
              </span>
              <span class='fmt-caption-delim'>
                <tab/>
              </span>
              <semx element='title' source='_95bac97e-a643-5082-5edf-b770370857c5'>Bibliography</semx>
            </fmt-title>
            <fmt-xref-label>Appendix A.3</fmt-xref-label>
            <references id='T' obligation='informative' normative='false' semx-id='T'>
              <title id='_2d029b9c-1d02-a806-f99d-dcf6c5619d1a'>Bibliography Subsection</title>
              <fmt-title depth='3' id='_8b2d8f8b-09f0-eb21-1972-314f6147aefe'>
                <span class='fmt-caption-label'>
                  A.3.1
                  <span class='fmt-clause-delim'>.</span>
                </span>
                <span class='fmt-caption-delim'>
                  <tab/>
                </span>
                <semx element='title' source='_2d029b9c-1d02-a806-f99d-dcf6c5619d1a'>Bibliography Subsection</semx>
              </fmt-title>
              <fmt-xref-label>Appendix A.3.1</fmt-xref-label>
            </references>
          </clause>
        </annex>
      </mpfd-standard>
    OUTPUT

    html = xmlpp(<<~"OUTPUT")
      <body lang='en'>
        <div class='title-section'>
          <p> </p>
        </div>
        <br/>
        <div class='prefatory-section'>
          <p> </p>
        </div>
        <br/>
        <div class='main-section'>
          <br/>
          <div id='_a7d017b4-3644-d3ae-36fd-39d4c02b30e0' class='TOC'>
            <h1 class='IntroTitle'>Table of contents</h1>
          </div>
          <br/>
          <div id='_595788d6-1ebe-4a99-de8c-3398a56bc1d3'>
            <h1 class='AbstractTitle'>Summary</h1>
            <p id='AA'>This is an abstract</p>
          </div>
          <br/>
          <div id='_6c511df2-990f-6192-72bc-fc9d5afaf86c'>
            <h1 class='ForewordTitle'>Foreword</h1>
            <p id='A'>This is a preamble</p>
          </div>
          <br/>
          <div class='Section3' id='B'>
            <h1 class='IntroTitle'>Introduction</h1>
            <div id='C'>
              <h2>Introduction Subsection</h2>
            </div>
          </div>
          <br/>
          <div id='H' class='Section3'>
            <h1 class='IntroTitle'>Terms, Definitions, Symbols and Abbreviated Terms</h1>
            <div id='I'>
              <h2>Normal Terms</h2>
              <p class='TermNum' id='J'/>
              <p class='Terms' style='text-align:left;'>
                <b>
                  <dfn>Term2</dfn>
                </b>
              </p>
            </div>
            <div id='K'>
              <h2>Symbols</h2>
              <div class='figdl'>
                <dl>
                  <dt>
                    <p>Symbol</p>
                  </dt>
                  <dd>Definition</dd>
                </dl>
              </div>
            </div>
          </div>
          <div id='D'>
            <h1>
              1
              <span class='fmt-clause-delim'>.</span>
                Scope
            </h1>
            <p id='E'>Text</p>
          </div>
          <div id='L' class='Symbols'>
            <h1>Symbols</h1>
            <div class='figdl'>
              <dl>
                <dt>
                  <p>Symbol</p>
                </dt>
                <dd>Definition</dd>
              </dl>
            </div>
          </div>
          <div id='M'>
            <h1>
              2
              <span class='fmt-clause-delim'>.</span>
                Clause 4
            </h1>
            <div id='N'>
              <h2>
                2.1
                <span class='fmt-clause-delim'>.</span>
                  Introduction
              </h2>
            </div>
            <div id='O'>
              <h2>
                2.2
                <span class='fmt-clause-delim'>.</span>
                  Clause 4.2
              </h2>
            </div>
          </div>
          <br/>
          <div id='P' class='Section3'>
            <h1 class='Annex'>
              <b>Appendix A</b>
              <br/>
              <br/>
              <b>Annex</b>
            </h1>
            <p style='display:none;' class='variant-title-toc'>Appendix A  Annex</p>
            <div id='Q'>
              <h2>
                A.1
                <span class='fmt-clause-delim'>.</span>
                  Annex A.1
              </h2>
              <div id='Q1'>
                <h3>
                  A.1.1
                  <span class='fmt-clause-delim'>.</span>
                    Annex A.1a
                </h3>
              </div>
            </div>
            <div>
              <h2 class='Section3'>
                A.2
                <span class='fmt-clause-delim'>.</span>
                  Normative References
              </h2>
            </div>
            <div id='S'>
              <h2>
                A.3
                <span class='fmt-clause-delim'>.</span>
                  Bibliography
              </h2>
              <div>
                <h3 class='Section3'>
                  A.3.1
                  <span class='fmt-clause-delim'>.</span>
                    Bibliography Subsection
                </h3>
              </div>
            </div>
          </div>
        </div>
      </body>
    OUTPUT

    word = xmlpp(<<~"OUTPUT")
      <body lang='EN-US' link='blue' vlink='#954F72'>
        <div class='WordSection1'>
          <p> </p>
        </div>
        <p class='section-break'>
          <br clear='all' class='section'/>
        </p>
        <div class='WordSection2'>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='_a7d017b4-3644-d3ae-36fd-39d4c02b30e0' class='TOC'>
            <p class='zzContents'>Table of contents</p>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='_595788d6-1ebe-4a99-de8c-3398a56bc1d3'>
            <h1 class='AbstractTitle'>Summary</h1>
            <p id='AA'>This is an abstract</p>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='_6c511df2-990f-6192-72bc-fc9d5afaf86c'>
            <h1 class='ForewordTitle'>Foreword</h1>
            <p id='A'>This is a preamble</p>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div class='Section3' id='B'>
            <h1 class='IntroTitle'>Introduction</h1>
            <div id='C'>
              <h2>Introduction Subsection</h2>
            </div>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='H' class='Section3'>
            <h1 class='IntroTitle'>Terms, Definitions, Symbols and Abbreviated Terms</h1>
            <div id='I'>
              <h2>Normal Terms</h2>
              <p class='TermNum' id='J'/>
              <p class='Terms' style='text-align:left;'>
                <b>Term2</b>
              </p>
            </div>
            <div id='K'>
              <h2>Symbols</h2>
              <div align='left'>
                <table class='dl'>
                  <tr>
                    <td valign='top' align='left'>
                      <p align='left' style='margin-left:0pt;text-align:left;'>Symbol</p>
                    </td>
                    <td valign='top'>Definition</td>
                  </tr>
                </table>
              </div>
            </div>
          </div>
          <p> </p>
        </div>
        <p class='section-break'>
          <br clear='all' class='section'/>
        </p>
        <div class='WordSection3'>
          <div id='D'>
            <h1>
              1
              <span class='fmt-clause-delim'>.</span>
              <span style='mso-tab-count:1'>  </span>
              Scope
            </h1>
            <p id='E'>Text</p>
          </div>
          <div id='L' class='Symbols'>
            <h1>Symbols</h1>
            <div align='left'>
              <table class='dl'>
                <tr>
                  <td valign='top' align='left'>
                    <p align='left' style='margin-left:0pt;text-align:left;'>Symbol</p>
                  </td>
                  <td valign='top'>Definition</td>
                </tr>
              </table>
            </div>
          </div>
          <div id='M'>
            <h1>
              2
              <span class='fmt-clause-delim'>.</span>
              <span style='mso-tab-count:1'>  </span>
              Clause 4
            </h1>
            <div id='N'>
              <h2>
                2.1
                <span class='fmt-clause-delim'>.</span>
                <span style='mso-tab-count:1'>  </span>
                Introduction
              </h2>
            </div>
            <div id='O'>
              <h2>
                2.2
                <span class='fmt-clause-delim'>.</span>
                <span style='mso-tab-count:1'>  </span>
                Clause 4.2
              </h2>
            </div>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='P' class='Section3'>
            <h1 class='Annex'>
              <b>Appendix A</b>
              <br/>
              <br/>
              <b>Annex</b>
            </h1>
            <p style='display:none;' class='variant-title-toc'>
              Appendix A
              <span style='mso-tab-count:1'>  </span>
              Annex
            </p>
            <div id='Q'>
              <h2>
                A.1
                <span class='fmt-clause-delim'>.</span>
                <span style='mso-tab-count:1'>  </span>
                Annex A.1
              </h2>
              <div id='Q1'>
                <h3>
                  A.1.1
                  <span class='fmt-clause-delim'>.</span>
                  <span style='mso-tab-count:1'>  </span>
                  Annex A.1a
                </h3>
              </div>
            </div>
            <div>
              <h2 class='Section3'>
                A.2
                <span class='fmt-clause-delim'>.</span>
                <span style='mso-tab-count:1'>  </span>
                Normative References
              </h2>
            </div>
            <div id='S'>
              <h2>
                A.3
                <span class='fmt-clause-delim'>.</span>
                <span style='mso-tab-count:1'>  </span>
                Bibliography
              </h2>
              <div>
                <h3 class='Section3'>
                  A.3.1
                  <span class='fmt-clause-delim'>.</span>
                  <span style='mso-tab-count:1'>  </span>
                  Bibliography Subsection
                </h3>
              </div>
            </div>
          </div>
        </div>
      </body>
    OUTPUT

    expect(xmlpp(IsoDoc::MPFA::PresentationXMLConvert.new({})
      .convert("test", input, true).sub(
        %r{<localized-strings>.*</localized-strings>}m, ""
      ))).to be_equivalent_to xmlpp(presxml)
    expect(xmlpp(
             IsoDoc::MPFA::HtmlConvert.new({}).convert("test", present(input), true)
             .gsub(%r{^.*<body}m, "<body")
             .gsub(%r{</body>.*}m, "</body>"),
           )).to be_equivalent_to html
    expect(xmlpp(
             IsoDoc::MPFA::WordConvert.new({}).convert("test", present(input), true)
              .gsub(%r{^.*<body}m, "<body")
              .gsub(%r{</body>.*}m, "</body>"),
           )).to be_equivalent_to word
  end

  it "injects JS into blank html" do
    system "rm -f test.html"
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :novalid:
      :no-pdf:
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

    expect(xmlpp(Asciidoctor
      .convert(input, backend: :mpfa, header_footer: true)))
      .to be_equivalent_to output
    html = File.read("test.html", encoding: "utf-8")
    expect(html).to match(%r{jquery\.min\.js})
    expect(html).to match(%r{Titillium Web})
  end

  it "processes Simplified Chinese" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="http://riboseinc.com/isoxml">
        <bibdata>
        <language>zh</language>
        <script>Hans</script>
        </bibdata>
        <preface>
          <foreword obligation="informative">
            <title>Foreword</title>
            <p id="A">This is a preamble</p>
          </foreword>
          <introduction id="B" obligation="informative"><title>Introduction</title>
            <clause id="C" inline-header="false" obligation="informative">
              <title>Introduction Subsection</title>
            </clause>
          </introduction>
          <clause id="H" obligation="normative"><title>Terms, Definitions, Symbols and Abbreviated Terms</title>
            <terms id="I" obligation="normative">
              <title>Normal Terms</title>
              <term id="J">
                <preferred><expression><name>Term2</name></expression></preferred>
              </term>
            </terms>
            <definitions id="K">
              <dl>
                <dt>Symbol</dt>
                <dd>Definition</dd>
              </dl>
            </definitions>
          </clause>
        </preface>
        <sections>
         <clause id="D" obligation="normative" type="scope">
           <title>Scope</title>
           <p id="E">Text</p>
         </clause>

         <definitions id="L">
           <dl>
           <dt>Symbol</dt>
           <dd>Definition</dd>
           </dl>
         </definitions>
         <clause id="M" inline-header="false" obligation="normative"><title>Clause 4</title><clause id="N" inline-header="false" obligation="normative">
           <title>Introduction</title>
         </clause>
         <clause id="O" inline-header="false" obligation="normative">
           <title>Clause 4.2</title>
         </clause></clause>

         </sections><annex id="P" inline-header="false" obligation="normative">
           <title>Annex</title>
           <clause id="Q" inline-header="false" obligation="normative">
           <title>Annex A.1</title>
           <clause id="Q1" inline-header="false" obligation="normative">
           <title>Annex A.1a</title>
           </clause>
         </clause>
         </annex><bibliography><references id="R" obligation="informative" normative="true">
           <title>Normative References</title>
         </references><clause id="S" obligation="informative">
           <title>Bibliography</title>
           <references id="T" obligation="informative" normative="false">
           <title>Bibliography Subsection</title>
         </references>
         </clause>
        </bibliography>
      </mpfd-standard>
    INPUT

    presxml = <<~OUTPUT
      <?xml version='1.0'?>
      <mpfd-standard xmlns='http://riboseinc.com/isoxml' type='presentation'>
        <bibdata>
          <language current='true'>zh</language>
          <script current='true'>Hans</script>
        </bibdata>
        <preface>
          <clause type='toc' id='_1ea4cd92-29d0-8b8e-cb86-c174e742e616' displayorder='1'>
            <fmt-title depth='1' id='_2988097a-36aa-e367-bb1b-7c0a5d26d1a2'>&#x76ee;&#x3000;&#x6b21;</fmt-title>
          </clause>
          <foreword obligation='informative' id='_3f05bdbc-fbbb-b654-e04c-4d0160750551' displayorder='2'>
            <title id='_265e6afa-ea7f-1f8e-f11f-3a7a3df5d5c4'>Foreword</title>
            <fmt-title depth='1' id='_e2c00c02-bb76-f09a-7df2-a50259d18c38'>
              <semx element='title' source='_265e6afa-ea7f-1f8e-f11f-3a7a3df5d5c4'>Foreword</semx>
            </fmt-title>
            <p id='A' semx-id='A'>This is a preamble</p>
          </foreword>
          <introduction id='B' obligation='informative' semx-id='B' displayorder='3'>
            <title id='_ec1ac47a-e5e3-9600-2b8d-5bc2f22f5daa'>Introduction</title>
            <fmt-title depth='1' id='_770bb146-e67b-e5a9-e5c0-7dd87cc20269'>
              <semx element='title' source='_ec1ac47a-e5e3-9600-2b8d-5bc2f22f5daa'>Introduction</semx>
            </fmt-title>
            <clause id='C' inline-header='false' obligation='informative' semx-id='C'>
              <title id='_168c6bf0-cd2c-9d6f-bba9-5e7d4a377ec5'>Introduction Subsection</title>
              <fmt-title depth='2' id='_5eb37b93-3157-9ca4-0c07-ad4e7373ad54'>
                <semx element='title' source='_168c6bf0-cd2c-9d6f-bba9-5e7d4a377ec5'>Introduction Subsection</semx>
              </fmt-title>
            </clause>
          </introduction>
          <clause id='H' obligation='normative' semx-id='H' displayorder='4'>
            <title id='_968165ec-38ff-3edb-6c23-e66e45b964d7'>Terms, Definitions, Symbols and Abbreviated Terms</title>
            <fmt-title depth='1' id='_9cb18475-8b70-4318-cd4d-8be2f76888d7'>
              <semx element='title' source='_968165ec-38ff-3edb-6c23-e66e45b964d7'>Terms, Definitions, Symbols and Abbreviated Terms</semx>
            </fmt-title>
            <terms id='I' obligation='normative' semx-id='I'>
              <title id='_70091430-cfdd-fecd-8a31-040b3e89e485'>Normal Terms</title>
              <fmt-title depth='2' id='_cee927b6-b9f7-26af-301a-53c0aeaaa808'>
                <semx element='title' source='_70091430-cfdd-fecd-8a31-040b3e89e485'>Normal Terms</semx>
              </fmt-title>
              <term id='J' semx-id='J'>
                <preferred id='_fd40b7ec-1aa5-c44c-c9cb-6746b0ad9c36'>
                  <expression>
                    <name id='_0075c97c-c151-ad2e-e256-e93a637d7fb6'>Term2</name>
                  </expression>
                </preferred>
                <fmt-preferred>
                  <p>
                    <semx element='preferred' source='_fd40b7ec-1aa5-c44c-c9cb-6746b0ad9c36'>
                      <strong>
                        <semx element='expression/name' source='_0075c97c-c151-ad2e-e256-e93a637d7fb6'>Term2</semx>
                      </strong>
                    </semx>
                  </p>
                </fmt-preferred>
              </term>
            </terms>
            <definitions id='K' semx-id='K'>
              <title id='_99dacd56-289d-f953-40e9-11e00dd867ab'>&#x7b26;&#x53f7;</title>
              <fmt-title depth='2' id='_c9e148f1-0867-5faf-0c52-1380e9dd96ec'>
                <semx element='title' source='_99dacd56-289d-f953-40e9-11e00dd867ab'>&#x7b26;&#x53f7;</semx>
              </fmt-title>
              <dl>
                <dt>Symbol</dt>
                <dd>Definition</dd>
              </dl>
            </definitions>
          </clause>
        </preface>
        <sections>
          <clause id='D' obligation='normative' type='scope' semx-id='D' displayorder='5'>
            <title id='_9ca0dc39-30dc-70f0-463a-22d2e7fc4c55'>Scope</title>
            <fmt-title depth='1' id='_70a1b1af-1e9d-0429-5c28-8d45a7adc7a2'>
              <span class='fmt-caption-label'>
                1
                <span class='fmt-clause-delim'>.</span>
              </span>
              <span class='fmt-caption-delim'>
                <tab/>
              </span>
              <semx element='title' source='_9ca0dc39-30dc-70f0-463a-22d2e7fc4c55'>Scope</semx>
            </fmt-title>
            <fmt-xref-label>&#x6bb5;1</fmt-xref-label>
            <p id='E' semx-id='E'>Text</p>
          </clause>
          <definitions id='L' semx-id='L' displayorder='7'>
            <title id='_ebe6367a-9cae-7068-ed34-5e4f46c8bd9c'>&#x7b26;&#x53f7;</title>
            <fmt-title depth='1' id='_57bcb6ea-e265-bbb8-12dc-b1efebbb6ead'>
              <semx element='title' source='_ebe6367a-9cae-7068-ed34-5e4f46c8bd9c'>&#x7b26;&#x3000;&#x53f7;</semx>
            </fmt-title>
            <dl>
              <dt>Symbol</dt>
              <dd>Definition</dd>
            </dl>
          </definitions>
          <clause id='M' inline-header='false' obligation='normative' semx-id='M' displayorder='8'>
            <title id='_4139cfc5-2fa6-1810-08c8-a94ad51162dc'>Clause 4</title>
            <fmt-title depth='1' id='_805003c3-e0e8-6d19-6343-5b5f6b52c667'>
              <span class='fmt-caption-label'>
                2
                <span class='fmt-clause-delim'>.</span>
              </span>
              <span class='fmt-caption-delim'>
                <tab/>
              </span>
              <semx element='title' source='_4139cfc5-2fa6-1810-08c8-a94ad51162dc'>Clause 4</semx>
            </fmt-title>
            <fmt-xref-label>&#x6bb5;2</fmt-xref-label>
            <clause id='N' inline-header='false' obligation='normative' semx-id='N'>
              <title id='_1d529819-cba6-718b-c97d-5e6316af0f5e'>Introduction</title>
              <fmt-title depth='2' id='_1275c422-7a2e-5fd2-cec1-ab188a0c9cf8'>
                <span class='fmt-caption-label'>
                  2.1
                  <span class='fmt-clause-delim'>.</span>
                </span>
                <span class='fmt-caption-delim'>
                  <tab/>
                </span>
                <semx element='title' source='_1d529819-cba6-718b-c97d-5e6316af0f5e'>Introduction</semx>
              </fmt-title>
              <fmt-xref-label>&#x6bb5;2.1</fmt-xref-label>
            </clause>
            <clause id='O' inline-header='false' obligation='normative' semx-id='O'>
              <title id='_150bf673-bfb8-ff25-04ab-262a42f1c0fb'>Clause 4.2</title>
              <fmt-title depth='2' id='_269cdd12-5f28-5dd3-bb2b-c256ff08d00f'>
                <span class='fmt-caption-label'>
                  2.2
                  <span class='fmt-clause-delim'>.</span>
                </span>
                <span class='fmt-caption-delim'>
                  <tab/>
                </span>
                <semx element='title' source='_150bf673-bfb8-ff25-04ab-262a42f1c0fb'>Clause 4.2</semx>
              </fmt-title>
              <fmt-xref-label>&#x6bb5;2.2</fmt-xref-label>
            </clause>
          </clause>
          <references id='R' obligation='informative' normative='true' semx-id='R' displayorder='6'>
            <title id='_893343e5-3c84-28f2-ba50-27466e973428'>Normative References</title>
            <fmt-title depth='1' id='_6b1ac4c1-b462-f094-7257-a52365347249'>
              <semx element='title' source='_893343e5-3c84-28f2-ba50-27466e973428'>Normative References</semx>
            </fmt-title>
          </references>
        </sections>
        <annex id='P' inline-header='false' obligation='normative' semx-id='P' autonum='A' displayorder='9'>
          <title id='_03dc8378-93a6-dc0a-c740-464a13dbf821'>Annex</title>
          <fmt-title id='_fb1568ef-ce56-f3d2-cf3a-33954ec569d1'>
            <span class='fmt-caption-label'>
              <strong>&#x9644;&#x5f55;A</strong>
            </span>
            <span class='fmt-caption-delim'>
              <br/>
              <br/>
            </span>
            <semx element='title' source='_03dc8378-93a6-dc0a-c740-464a13dbf821'>
              <strong>Annex</strong>
            </semx>
          </fmt-title>
          <fmt-xref-label>&#x9644;&#x5f55;A</fmt-xref-label>
          <variant-title type='toc'>
            <span class='fmt-caption-label'>&#x9644;&#x5f55;A</span>
            <span class='fmt-caption-delim'>
              <tab/>
            </span>
            <semx element='title' source='_03dc8378-93a6-dc0a-c740-464a13dbf821'>Annex</semx>
          </variant-title>
          <clause id='Q' inline-header='false' obligation='normative' semx-id='Q'>
            <title id='_398c7b69-bf54-3f1e-7e88-ba20b2b8cacf'>Annex A.1</title>
            <fmt-title depth='2' id='_2a2df26b-dfc5-0593-82ec-b0e9c7a2e32c'>
              <span class='fmt-caption-label'>
                A&#x3002;1
                <span class='fmt-clause-delim'>.</span>
              </span>
              <span class='fmt-caption-delim'>
                <tab/>
              </span>
              <semx element='title' source='_398c7b69-bf54-3f1e-7e88-ba20b2b8cacf'>Annex A.1</semx>
            </fmt-title>
            <fmt-xref-label>&#x9644;&#x5f55;A&#x3002;1</fmt-xref-label>
            <clause id='Q1' inline-header='false' obligation='normative' semx-id='Q1'>
              <title id='_94525068-c1ac-9b9f-df91-b4db2bce4735'>Annex A.1a</title>
              <fmt-title depth='3' id='_d2990fa5-bb98-769f-303e-bf1a09e0b1f8'>
                <span class='fmt-caption-label'>
                  A&#x3002;1.1
                  <span class='fmt-clause-delim'>.</span>
                </span>
                <span class='fmt-caption-delim'>
                  <tab/>
                </span>
                <semx element='title' source='_94525068-c1ac-9b9f-df91-b4db2bce4735'>Annex A.1a</semx>
              </fmt-title>
              <fmt-xref-label>&#x9644;&#x5f55;A&#x3002;1.1</fmt-xref-label>
            </clause>
          </clause>
        </annex>
        <bibliography>
          <clause id='S' obligation='informative' semx-id='S' displayorder='10'>
            <title id='_3b947b42-9f23-8978-866f-b823ec9ee009'>Bibliography</title>
            <fmt-title depth='1' id='_df58e1c0-2fcf-b033-2e58-b374f3e282c2'>
              <semx element='title' source='_3b947b42-9f23-8978-866f-b823ec9ee009'>Bibliography</semx>
            </fmt-title>
            <references id='T' obligation='informative' normative='false' semx-id='T'>
              <title id='_ca90a25c-b44d-632d-1314-08fc5667c6cf'>Bibliography Subsection</title>
              <fmt-title depth='2' id='_cb05bc75-3b68-b753-9377-cfec46b89c5b'>
                <semx element='title' source='_ca90a25c-b44d-632d-1314-08fc5667c6cf'>Bibliography Subsection</semx>
              </fmt-title>
            </references>
          </clause>
        </bibliography>
      </mpfd-standard>
    OUTPUT

    html = xmlpp(<<~"OUTPUT")
      <body lang='zh'>
        <div class='title-section'>
          <p> </p>
        </div>
        <br/>
        <div class='prefatory-section'>
          <p> </p>
        </div>
        <br/>
        <div class='main-section'>
          <br/>
          <div id='_1ea4cd92-29d0-8b8e-cb86-c174e742e616' class='TOC'>
            <h1 class='IntroTitle'>目　次</h1>
          </div>
          <br/>
          <div id='_3f05bdbc-fbbb-b654-e04c-4d0160750551'>
            <h1 class='ForewordTitle'>Foreword</h1>
            <p id='A'>This is a preamble</p>
          </div>
          <br/>
          <div class='Section3' id='B'>
            <h1 class='IntroTitle'>Introduction</h1>
            <div id='C'>
              <h2>Introduction Subsection</h2>
            </div>
          </div>
          <br/>
          <div id='H' class='Section3'>
            <h1 class='IntroTitle'>Terms, Definitions, Symbols and Abbreviated Terms</h1>
            <div id='I'>
              <h2>Normal Terms</h2>
              <p class='TermNum' id='J'/>
              <p class='Terms' style='text-align:left;'>
                <b>
                  <dfn>Term2</dfn>
                </b>
              </p>
            </div>
            <div id='K'>
              <h2>符号</h2>
              <div class='figdl'>
                <dl>
                  <dt>
                    <p>Symbol</p>
                  </dt>
                  <dd>Definition</dd>
                </dl>
              </div>
            </div>
          </div>
          <div id='D'>
            <h1>
              1
              <span class='fmt-clause-delim'>.</span>
              　Scope
            </h1>
            <p id='E'>Text</p>
          </div>
          <div>
            <h1>Normative References</h1>
          </div>
          <div id='L' class='Symbols'>
            <h1>符　号</h1>
            <div class='figdl'>
              <dl>
                <dt>
                  <p>Symbol</p>
                </dt>
                <dd>Definition</dd>
              </dl>
            </div>
          </div>
          <div id='M'>
            <h1>
              2
              <span class='fmt-clause-delim'>.</span>
              　Clause 4
            </h1>
            <div id='N'>
              <h2>
                2.1
                <span class='fmt-clause-delim'>.</span>
                　Introduction
              </h2>
            </div>
            <div id='O'>
              <h2>
                2.2
                <span class='fmt-clause-delim'>.</span>
                　Clause 4.2
              </h2>
            </div>
          </div>
          <br/>
          <div id='P' class='Section3'>
            <h1 class='Annex'>
              <b>附录A</b>
              <br/>
              <br/>
              <b>Annex</b>
            </h1>
            <p style='display:none;' class='variant-title-toc'>附录A　Annex</p>
            <div id='Q'>
              <h2>
                A。1
                <span class='fmt-clause-delim'>.</span>
                　Annex A.1
              </h2>
              <div id='Q1'>
                <h3>
                  A。1.1
                  <span class='fmt-clause-delim'>.</span>
                  　Annex A.1a
                </h3>
              </div>
            </div>
          </div>
          <br/>
          <div>
            <h1 class='Section3'>Bibliography</h1>
            <div>
              <h2 class='Section3'>Bibliography Subsection</h2>
            </div>
          </div>
        </div>
      </body>
    OUTPUT

    word = <<~OUTPUT
      <body lang='EN-US' link='blue' vlink='#954F72'>
        <div class='WordSection1'>
          <p> </p>
        </div>
        <p class='section-break'>
          <br clear='all' class='section'/>
        </p>
        <div class='WordSection2'>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='_1ea4cd92-29d0-8b8e-cb86-c174e742e616' class='TOC'>
            <p class='zzContents'>目　次</p>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='_3f05bdbc-fbbb-b654-e04c-4d0160750551'>
            <h1 class='ForewordTitle'>Foreword</h1>
            <p id='A'>This is a preamble</p>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div class='Section3' id='B'>
            <h1 class='IntroTitle'>Introduction</h1>
            <div id='C'>
              <h2>Introduction Subsection</h2>
            </div>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='H' class='Section3'>
            <h1 class='IntroTitle'>Terms, Definitions, Symbols and Abbreviated Terms</h1>
            <div id='I'>
              <h2>Normal Terms</h2>
              <p class='TermNum' id='J'/>
              <p class='Terms' style='text-align:left;'>
                <b>Term2</b>
              </p>
            </div>
            <div id='K'>
              <h2>符号</h2>
              <div align='left'>
                <table class='dl'>
                  <tr>
                    <td valign='top' align='left'>
                      <p align='left' style='margin-left:0pt;text-align:left;'>Symbol</p>
                    </td>
                    <td valign='top'>Definition</td>
                  </tr>
                </table>
              </div>
            </div>
          </div>
          <p> </p>
        </div>
        <p class='section-break'>
          <br clear='all' class='section'/>
        </p>
        <div class='WordSection3'>
          <div id='D'>
            <h1>
              1
              <span class='fmt-clause-delim'>.</span>
              <span style='mso-tab-count:1'>  </span>
              Scope
            </h1>
            <p id='E'>Text</p>
          </div>
          <div>
            <h1>Normative References</h1>
          </div>
          <div id='L' class='Symbols'>
            <h1>符　号</h1>
            <div align='left'>
              <table class='dl'>
                <tr>
                  <td valign='top' align='left'>
                    <p align='left' style='margin-left:0pt;text-align:left;'>Symbol</p>
                  </td>
                  <td valign='top'>Definition</td>
                </tr>
              </table>
            </div>
          </div>
          <div id='M'>
            <h1>
              2
              <span class='fmt-clause-delim'>.</span>
              <span style='mso-tab-count:1'>  </span>
              Clause 4
            </h1>
            <div id='N'>
              <h2>
                2.1
                <span class='fmt-clause-delim'>.</span>
                <span style='mso-tab-count:1'>  </span>
                Introduction
              </h2>
            </div>
            <div id='O'>
              <h2>
                2.2
                <span class='fmt-clause-delim'>.</span>
                <span style='mso-tab-count:1'>  </span>
                Clause 4.2
              </h2>
            </div>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='P' class='Section3'>
            <h1 class='Annex'>
              <b>附录A</b>
              <br/>
              <br/>
              <b>Annex</b>
            </h1>
            <p style='display:none;' class='variant-title-toc'>
              附录A
              <span style='mso-tab-count:1'>  </span>
              Annex
            </p>
            <div id='Q'>
              <h2>
                A。1
                <span class='fmt-clause-delim'>.</span>
                <span style='mso-tab-count:1'>  </span>
                Annex A.1
              </h2>
              <div id='Q1'>
                <h3>
                  A。1.1
                  <span class='fmt-clause-delim'>.</span>
                  <span style='mso-tab-count:1'>  </span>
                  Annex A.1a
                </h3>
              </div>
            </div>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div>
            <h1 class='Section3'>Bibliography</h1>
            <div>
              <h2 class='Section3'>Bibliography Subsection</h2>
            </div>
          </div>
        </div>
      </body>
    OUTPUT

    expect(xmlpp(IsoDoc::MPFA::PresentationXMLConvert.new({})
      .convert("test", input, true).sub(
        %r{<localized-strings>.*</localized-strings>}m, ""
      ))).to be_equivalent_to xmlpp(presxml)
    expect(xmlpp(
             IsoDoc::MPFA::HtmlConvert.new({}).convert("test", present(input), true)
             .gsub(%r{^.*<body}m, "<body")
             .gsub(%r{</body>.*}m, "</body>"),
           )).to be_equivalent_to xmlpp(html)

    expect(xmlpp(
             IsoDoc::MPFA::WordConvert.new({}).convert("test", present(input), true)
              .gsub(%r{^.*<body}m, "<body")
              .gsub(%r{</body>.*}m, "</body>"),
           )).to be_equivalent_to xmlpp(word)
  end

  it "processes containers" do
    input = <<~INPUT
            <mpfd-standard xmlns="https://open.ribose.com/standards/rsd">
      <sections>
          <clause id="A">
              <title>A</title>
              <p>
              <xref target="A"/>
              <xref target="B"/>
              <xref target="C"/>
              <xref target="D"/>
              <xref target="E"/>
              <xref target="F"/>
              <xref target="G"/>
              <xref target="AA"/>
              <xref target="AB"/>
              <xref target="AC"/>
              <xref target="AD"/>
              <xref target="AE"/>
              <xref target="AF"/>
              <xref target="AG"/>
              </p>
          </clause>
          <clause id="B" container="true">
              <title>B</title>
              <clause id="C" inline-header="true">
                  <title>C</title>
                  <clause id="D" inline-header="true">
                      <title>D</title>
                  </clause>
              </clause>
              <clause id="E" container="true">
                  <title>E</title>
                  <clause id="F">
                      <title>F</title>
                  </clause>
                  <clause id="G">
                      <title>G</title>
                  </clause>
              </clause>
          </clause>
      </sections>
      <annex id="A0"><title>Annex</title>
          <clause id="AA">
              <title>A</title>
          </clause>
          <clause id="AB" container="true">
              <title>B</title>
              <clause id="AC">
                  <title>C</title>
                  <clause id="AD">
                      <title>D</title>
                  </clause>
              </clause>
              <clause id="AE" container="true">
                  <title>E</title>
                  <clause id="AF">
                      <title>F</title>
                  </clause>
                  <clause id="AG">
                      <title>G</title>
                  </clause>
              </clause>
          </clause>
      </annex>
      </mpfd-standard>
    INPUT
    presxml = <<~OUTPUT
      <?xml version='1.0'?>
      <mpfd-standard xmlns='https://open.ribose.com/standards/rsd' type='presentation'>
        <preface>
          <clause type='toc' id='_592b939f-58cc-3810-134c-af74e4d409c2' displayorder='1'>
            <fmt-title depth='1' id='_a07a78eb-257f-d33c-03db-019a03e83217'>Table of contents</fmt-title>
          </clause>
        </preface>
        <sections>
          <clause id='A' semx-id='A' displayorder='2'>
            <title id='_27f40ead-d1a5-1ea4-1b94-076c4a4cf947'>A</title>
            <fmt-title depth='1' id='_72459005-f969-e336-50bc-869e5a6d679b'>
              <span class='fmt-caption-label'>
                1
                <span class='fmt-clause-delim'>.</span>
              </span>
              <span class='fmt-caption-delim'>
                <tab/>
              </span>
              <semx element='title' source='_27f40ead-d1a5-1ea4-1b94-076c4a4cf947'>A</semx>
            </fmt-title>
            <fmt-xref-label>Paragraph 1</fmt-xref-label>
            <p>
              <xref target='A' id='_5e84cdbc-f00f-f88a-7042-82655ab1d293'/>
              <semx element='xref' source='_5e84cdbc-f00f-f88a-7042-82655ab1d293'>
                <fmt-xref target='A'>Paragraph 1</fmt-xref>
              </semx>
              <xref target='B' id='_26a15f70-88dd-4f76-b5be-46d14b9a9bd7'/>
              <semx element='xref' source='_26a15f70-88dd-4f76-b5be-46d14b9a9bd7'>
                <fmt-xref target='B'>B</fmt-xref>
              </semx>
              <xref target='C' id='_75cff61c-4fe7-c60e-9d88-734f4a457fe8'/>
              <semx element='xref' source='_75cff61c-4fe7-c60e-9d88-734f4a457fe8'>
                <fmt-xref target='C'>Paragraph 2</fmt-xref>
              </semx>
              <xref target='D' id='_cd9644fa-6c56-0c36-d8f7-79ac27f41397'/>
              <semx element='xref' source='_cd9644fa-6c56-0c36-d8f7-79ac27f41397'>
                <fmt-xref target='D'>Paragraph 2.1</fmt-xref>
              </semx>
              <xref target='E' id='_999de3b6-2248-b9ef-4c3d-f69a9d7f346b'/>
              <semx element='xref' source='_999de3b6-2248-b9ef-4c3d-f69a9d7f346b'>
                <fmt-xref target='E'>E</fmt-xref>
              </semx>
              <xref target='F' id='_d927f7e0-6d56-45ac-e682-5cbf19f7d081'/>
              <semx element='xref' source='_d927f7e0-6d56-45ac-e682-5cbf19f7d081'>
                <fmt-xref target='F'>Paragraph 3</fmt-xref>
              </semx>
              <xref target='G' id='_d279647e-7fc3-d8ee-b432-509567def3e1'/>
              <semx element='xref' source='_d279647e-7fc3-d8ee-b432-509567def3e1'>
                <fmt-xref target='G'>Paragraph 4</fmt-xref>
              </semx>
              <xref target='AA' id='_a201cdbd-d04c-f4ae-1fd0-6de8d14158a8'/>
              <semx element='xref' source='_a201cdbd-d04c-f4ae-1fd0-6de8d14158a8'>
                <fmt-xref target='AA'>Appendix A.1</fmt-xref>
              </semx>
              <xref target='AB' id='_7c2a2d75-47d8-fdb2-b59b-cd44d393c1d0'/>
              <semx element='xref' source='_7c2a2d75-47d8-fdb2-b59b-cd44d393c1d0'>
                <fmt-xref target='AB'>B</fmt-xref>
              </semx>
              <xref target='AC' id='_9c632312-2c83-9ee3-343d-8d42096e9ea9'/>
              <semx element='xref' source='_9c632312-2c83-9ee3-343d-8d42096e9ea9'>
                <fmt-xref target='AC'>Appendix A.1.1</fmt-xref>
              </semx>
              <xref target='AD' id='_91ed01e5-38d5-3fca-a371-4103a5829282'/>
              <semx element='xref' source='_91ed01e5-38d5-3fca-a371-4103a5829282'>
                <fmt-xref target='AD'>Appendix A.1.1.1</fmt-xref>
              </semx>
              <xref target='AE' id='_89166cb9-f19c-0bc8-0f9f-0e223d5599dc'/>
              <semx element='xref' source='_89166cb9-f19c-0bc8-0f9f-0e223d5599dc'>
                <fmt-xref target='AE'>E</fmt-xref>
              </semx>
              <xref target='AF' id='_fe043750-0e00-4adc-d0a6-d3279da626a6'/>
              <semx element='xref' source='_fe043750-0e00-4adc-d0a6-d3279da626a6'>
                <fmt-xref target='AF'>Appendix A.1.1.1</fmt-xref>
              </semx>
              <xref target='AG' id='_18091e14-d045-f059-2cbe-a67fdef5808e'/>
              <semx element='xref' source='_18091e14-d045-f059-2cbe-a67fdef5808e'>
                <fmt-xref target='AG'>Appendix A.1.1.2</fmt-xref>
              </semx>
            </p>
          </clause>
          <clause id='B' container='true' semx-id='B' displayorder='3'>
            <title id='_a36012eb-a3e3-1b8e-643d-7b356319d476'>B</title>
            <fmt-title depth='1' id='_b0080ce1-52c7-b0d2-8317-ced4936dc028'>
              <semx element='title' source='_a36012eb-a3e3-1b8e-643d-7b356319d476'>B</semx>
            </fmt-title>
            <clause id='C' inline-header='true' semx-id='C'>
              <title id='_0c756344-9e23-0d32-bb8f-0547f0354690'>C</title>
              <fmt-title depth='1' id='_6c679ade-4d75-c212-70c4-deaa511b8b17'>
                <span class='fmt-caption-label'>
                  2
                  <span class='fmt-clause-delim'>.</span>
                </span>
                <span class='fmt-caption-delim'>
                  <tab/>
                </span>
                <semx element='title' source='_0c756344-9e23-0d32-bb8f-0547f0354690'>C</semx>
              </fmt-title>
              <fmt-xref-label>Paragraph 2</fmt-xref-label>
              <clause id='D' inline-header='true' semx-id='D'>
                <title id='_c34e231b-1720-7b09-5948-aed6cc3efa3e'>D</title>
                <fmt-title depth='2' id='_0d435fc3-2384-0cb6-84a9-535945e3604d'>
                  <span class='fmt-caption-label'>
                    2.1
                    <span class='fmt-clause-delim'>.</span>
                  </span>
                  <span class='fmt-caption-delim'>
                    <tab/>
                  </span>
                  <semx element='title' source='_c34e231b-1720-7b09-5948-aed6cc3efa3e'>D</semx>
                </fmt-title>
                <fmt-xref-label>Paragraph 2.1</fmt-xref-label>
              </clause>
            </clause>
            <clause id='E' container='true' semx-id='E'>
              <title id='_c07b804d-718c-2a31-ece3-52515ff8f8c6'>E</title>
              <fmt-title depth='2' id='_9cbde05e-e905-eff4-1edf-f1c5da5b2856'>
                <semx element='title' source='_c07b804d-718c-2a31-ece3-52515ff8f8c6'>E</semx>
              </fmt-title>
              <clause id='F' semx-id='F'>
                <title id='_c21cd9ae-e4a5-3a37-ff49-bb009d9aafe1'>F</title>
                <fmt-title depth='2' id='_b7b62c3b-dfbf-733b-c910-d6bc0efe9aa2'>
                  <span class='fmt-caption-label'>
                    3
                    <span class='fmt-clause-delim'>.</span>
                  </span>
                  <span class='fmt-caption-delim'>
                    <tab/>
                  </span>
                  <semx element='title' source='_c21cd9ae-e4a5-3a37-ff49-bb009d9aafe1'>F</semx>
                </fmt-title>
                <fmt-xref-label>Paragraph 3</fmt-xref-label>
              </clause>
              <clause id='G' semx-id='G'>
                <title id='_6de2a1f8-158b-cbf3-6ad1-ff52b01f966d'>G</title>
                <fmt-title depth='2' id='_d4906836-4f8b-2d55-aeef-b59aa4ed3cc1'>
                  <span class='fmt-caption-label'>
                    4
                    <span class='fmt-clause-delim'>.</span>
                  </span>
                  <span class='fmt-caption-delim'>
                    <tab/>
                  </span>
                  <semx element='title' source='_6de2a1f8-158b-cbf3-6ad1-ff52b01f966d'>G</semx>
                </fmt-title>
                <fmt-xref-label>Paragraph 4</fmt-xref-label>
              </clause>
            </clause>
          </clause>
        </sections>
        <annex id='A0' semx-id='A0' autonum='A' displayorder='4'>
          <title id='_3b5d8f55-29e9-88f2-ccd3-e8c15b128dd5'>Annex</title>
          <fmt-title id='_f7dc14aa-4ab7-6819-225a-f1612cb80875'>
            <span class='fmt-caption-label'>
              <strong>Appendix A</strong>
            </span>
            <span class='fmt-caption-delim'>
              <br/>
              <br/>
            </span>
            <semx element='title' source='_3b5d8f55-29e9-88f2-ccd3-e8c15b128dd5'>
              <strong>Annex</strong>
            </semx>
          </fmt-title>
          <fmt-xref-label>Appendix A</fmt-xref-label>
          <variant-title type='toc'>
            <span class='fmt-caption-label'>Appendix A</span>
            <span class='fmt-caption-delim'>
              <tab/>
            </span>
            <semx element='title' source='_3b5d8f55-29e9-88f2-ccd3-e8c15b128dd5'>Annex</semx>
          </variant-title>
          <clause id='AA' semx-id='AA'>
            <title id='_75ba5c37-afde-e633-e7ff-c5b469dbdd52'>A</title>
            <fmt-title depth='2' id='_029a1f63-375e-d04d-2af7-1b04218f0466'>
              <span class='fmt-caption-label'>
                A.1
                <span class='fmt-clause-delim'>.</span>
              </span>
              <span class='fmt-caption-delim'>
                <tab/>
              </span>
              <semx element='title' source='_75ba5c37-afde-e633-e7ff-c5b469dbdd52'>A</semx>
            </fmt-title>
            <fmt-xref-label>Appendix A.1</fmt-xref-label>
          </clause>
          <clause id='AB' container='true' semx-id='AB'>
            <title id='_34c7a6df-d749-544b-63f4-c4a901288012'>B</title>
            <fmt-title depth='1' id='_861e9b59-a9dc-8af9-8bd1-bb4aa850e175'>
              <semx element='title' source='_34c7a6df-d749-544b-63f4-c4a901288012'>B</semx>
            </fmt-title>
            <clause id='AC' semx-id='AC'>
              <title id='_598bbc7c-ca22-7a0a-08a9-31577b98ba70'>C</title>
              <fmt-title depth='3' id='_e448dd77-f31c-be1c-fc2a-6ec5bc50ea7c'>
                <span class='fmt-caption-label'>
                  A.1.1
                  <span class='fmt-clause-delim'>.</span>
                </span>
                <span class='fmt-caption-delim'>
                  <tab/>
                </span>
                <semx element='title' source='_598bbc7c-ca22-7a0a-08a9-31577b98ba70'>C</semx>
              </fmt-title>
              <fmt-xref-label>Appendix A.1.1</fmt-xref-label>
              <clause id='AD' semx-id='AD'>
                <title id='_656f4986-36f6-24b0-9a65-1878bbdb98ec'>D</title>
                <fmt-title depth='4' id='_1a1aff9a-6c22-57df-7d3e-0b5c767d31b9'>
                  <span class='fmt-caption-label'>
                    A.1.1.1
                    <span class='fmt-clause-delim'>.</span>
                  </span>
                  <span class='fmt-caption-delim'>
                    <tab/>
                  </span>
                  <semx element='title' source='_656f4986-36f6-24b0-9a65-1878bbdb98ec'>D</semx>
                </fmt-title>
                <fmt-xref-label>Appendix A.1.1.1</fmt-xref-label>
              </clause>
            </clause>
            <clause id='AE' container='true' semx-id='AE'>
              <title id='_8c1a03c1-b249-85cc-3a26-0f4d4f0bd079'>E</title>
              <fmt-title depth='2' id='_3f392446-7637-95ef-bd68-7b5b3401a397'>
                <semx element='title' source='_8c1a03c1-b249-85cc-3a26-0f4d4f0bd079'>E</semx>
              </fmt-title>
              <clause id='AF' semx-id='AF'>
                <title id='_769a1308-9395-ff23-ab23-6816c01a3b42'>F</title>
                <fmt-title depth='4' id='_e5e7c9a4-6d19-5833-2856-d6abb55afedd'>
                  <span class='fmt-caption-label'>
                    A.1.1.1
                    <span class='fmt-clause-delim'>.</span>
                  </span>
                  <span class='fmt-caption-delim'>
                    <tab/>
                  </span>
                  <semx element='title' source='_769a1308-9395-ff23-ab23-6816c01a3b42'>F</semx>
                </fmt-title>
                <fmt-xref-label>Appendix A.1.1.1</fmt-xref-label>
              </clause>
              <clause id='AG' semx-id='AG'>
                <title id='_2d4cd37b-9846-18c1-314d-edc5839395ad'>G</title>
                <fmt-title depth='4' id='_ff59f0eb-3648-a052-417a-019a4e780d88'>
                  <span class='fmt-caption-label'>
                    A.1.1.2
                    <span class='fmt-clause-delim'>.</span>
                  </span>
                  <span class='fmt-caption-delim'>
                    <tab/>
                  </span>
                  <semx element='title' source='_2d4cd37b-9846-18c1-314d-edc5839395ad'>G</semx>
                </fmt-title>
                <fmt-xref-label>Appendix A.1.1.2</fmt-xref-label>
              </clause>
            </clause>
          </clause>
        </annex>
      </mpfd-standard>
    OUTPUT

    html = <<~OUTPUT
      <body lang='en'>
        <div class='title-section'>
          <p> </p>
        </div>
        <br/>
        <div class='prefatory-section'>
          <p> </p>
        </div>
        <br/>
        <div class='main-section'>
          <br/>
          <div id='_592b939f-58cc-3810-134c-af74e4d409c2' class='TOC'>
            <h1 class='IntroTitle'>Table of contents</h1>
          </div>
          <div id='A'>
            <h1>
              1
              <span class='fmt-clause-delim'>.</span>
                A
            </h1>
            <p>
              <a href='#A'>Paragraph 1</a>
              <a href='#B'>B</a>
              <a href='#C'>Paragraph 2</a>
              <a href='#D'>Paragraph 2.1</a>
              <a href='#E'>E</a>
              <a href='#F'>Paragraph 3</a>
              <a href='#G'>Paragraph 4</a>
              <a href='#AA'>Appendix A.1</a>
              <a href='#AB'>B</a>
              <a href='#AC'>Appendix A.1.1</a>
              <a href='#AD'>Appendix A.1.1.1</a>
              <a href='#AE'>E</a>
              <a href='#AF'>Appendix A.1.1.1</a>
              <a href='#AG'>Appendix A.1.1.2</a>
            </p>
          </div>
          <div id='B'>
            <h1>B</h1>
            <div id='C'>
              <span class='zzMoveToFollowing inline-header'>
                <b>
                  2
                  <span class='fmt-clause-delim'>.</span>
                    C  
                </b>
              </span>
              <div id='D'>
                <span class='zzMoveToFollowing inline-header'>
                  <b>
                    2.1
                    <span class='fmt-clause-delim'>.</span>
                      D  
                  </b>
                </span>
              </div>
            </div>
            <div id='E'>
              <h2 class='containerhdr'>E</h2>
              <div id='F'>
                <h2>
                  3
                  <span class='fmt-clause-delim'>.</span>
                    F
                </h2>
              </div>
              <div id='G'>
                <h2>
                  4
                  <span class='fmt-clause-delim'>.</span>
                    G
                </h2>
              </div>
            </div>
          </div>
          <br/>
          <div id='A0' class='Section3'>
            <h1 class='Annex'>
              <b>Appendix A</b>
              <br/>
              <br/>
              <b>Annex</b>
            </h1>
            <p style='display:none;' class='variant-title-toc'>Appendix A  Annex</p>
            <div id='AA'>
              <h2>
                A.1
                <span class='fmt-clause-delim'>.</span>
                  A
              </h2>
            </div>
            <div id='AB'>
              <h1 class='containerhdr'>B</h1>
              <div id='AC'>
                <h3>
                  A.1.1
                  <span class='fmt-clause-delim'>.</span>
                    C
                </h3>
                <div id='AD'>
                  <h4>
                    A.1.1.1
                    <span class='fmt-clause-delim'>.</span>
                      D
                  </h4>
                </div>
              </div>
              <div id='AE'>
                <h2 class='containerhdr'>E</h2>
                <div id='AF'>
                  <h4>
                    A.1.1.1
                    <span class='fmt-clause-delim'>.</span>
                      F
                  </h4>
                </div>
                <div id='AG'>
                  <h4>
                    A.1.1.2
                    <span class='fmt-clause-delim'>.</span>
                      G
                  </h4>
                </div>
              </div>
            </div>
          </div>
        </div>
      </body>
    OUTPUT
    word = <<~OUTPUT
      <body lang='EN-US' link='blue' vlink='#954F72'>
        <div class='WordSection1'>
          <p> </p>
        </div>
        <p class='section-break'>
          <br clear='all' class='section'/>
        </p>
        <div class='WordSection2'>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='_592b939f-58cc-3810-134c-af74e4d409c2' class='TOC'>
            <p class='zzContents'>Table of contents</p>
          </div>
          <p> </p>
        </div>
        <p class='section-break'>
          <br clear='all' class='section'/>
        </p>
        <div class='WordSection3'>
          <div id='A'>
            <h1>
              1
              <span class='fmt-clause-delim'>.</span>
              <span style='mso-tab-count:1'>  </span>
              A
            </h1>
            <p>
              <a href='#A'>Paragraph 1</a>
              <a href='#B'>B</a>
              <a href='#C'>Paragraph 2</a>
              <a href='#D'>Paragraph 2.1</a>
              <a href='#E'>E</a>
              <a href='#F'>Paragraph 3</a>
              <a href='#G'>Paragraph 4</a>
              <a href='#AA'>Appendix A.1</a>
              <a href='#AB'>B</a>
              <a href='#AC'>Appendix A.1.1</a>
              <a href='#AD'>Appendix A.1.1.1</a>
              <a href='#AE'>E</a>
              <a href='#AF'>Appendix A.1.1.1</a>
              <a href='#AG'>Appendix A.1.1.2</a>
            </p>
          </div>
          <div id='B'>
            <h1>B</h1>
            <div id='C'>
              <span class='zzMoveToFollowing inline-header'>
                <b>
                  2
                  <span class='fmt-clause-delim'>.</span>
                  <span style='mso-tab-count:1'>  </span>
                  C
                  <span style='mso-tab-count:1'>  </span>
                </b>
              </span>
              <div id='D'>
                <span class='zzMoveToFollowing inline-header'>
                  <b>
                    2.1
                    <span class='fmt-clause-delim'>.</span>
                    <span style='mso-tab-count:1'>  </span>
                    D
                    <span style='mso-tab-count:1'>  </span>
                  </b>
                </span>
              </div>
            </div>
            <div id='E'>
              <h2 class='containerhdr'>E</h2>
              <div id='F'>
                <h2>
                  3
                  <span class='fmt-clause-delim'>.</span>
                  <span style='mso-tab-count:1'>  </span>
                  F
                </h2>
              </div>
              <div id='G'>
                <h2>
                  4
                  <span class='fmt-clause-delim'>.</span>
                  <span style='mso-tab-count:1'>  </span>
                  G
                </h2>
              </div>
            </div>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='A0' class='Section3'>
            <h1 class='Annex'>
              <b>Appendix A</b>
              <br/>
              <br/>
              <b>Annex</b>
            </h1>
            <p style='display:none;' class='variant-title-toc'>
              Appendix A
              <span style='mso-tab-count:1'>  </span>
              Annex
            </p>
            <div id='AA'>
              <h2>
                A.1
                <span class='fmt-clause-delim'>.</span>
                <span style='mso-tab-count:1'>  </span>
                A
              </h2>
            </div>
            <div id='AB'>
              <h1 class='containerhdr'>B</h1>
              <div id='AC'>
                <h3>
                  A.1.1
                  <span class='fmt-clause-delim'>.</span>
                  <span style='mso-tab-count:1'>  </span>
                  C
                </h3>
                <div id='AD'>
                  <h4>
                    A.1.1.1
                    <span class='fmt-clause-delim'>.</span>
                    <span style='mso-tab-count:1'>  </span>
                    D
                  </h4>
                </div>
              </div>
              <div id='AE'>
                <h2 class='containerhdr'>E</h2>
                <div id='AF'>
                  <h4>
                    A.1.1.1
                    <span class='fmt-clause-delim'>.</span>
                    <span style='mso-tab-count:1'>  </span>
                    F
                  </h4>
                </div>
                <div id='AG'>
                  <h4>
                    A.1.1.2
                    <span class='fmt-clause-delim'>.</span>
                    <span style='mso-tab-count:1'>  </span>
                    G
                  </h4>
                </div>
              </div>
            </div>
          </div>
        </div>
      </body>
    OUTPUT
    expect(xmlpp(IsoDoc::MPFA::PresentationXMLConvert.new({})
      .convert("test", input, true)
      .gsub(%r{^.*<body}m, "<body")
      .gsub(%r{</body>.*}m, "</body>"))).to be_equivalent_to xmlpp(presxml)
    expect(xmlpp(IsoDoc::MPFA::HtmlConvert.new({})
      .convert("test", present(input), true)
      .gsub(%r{^.*<body}m, "<body")
      .gsub(%r{</body>.*}m, "</body>"))).to be_equivalent_to xmlpp(html)
    expect(xmlpp(IsoDoc::MPFA::WordConvert.new({})
      .convert("test", present(input), true)
      .gsub(%r{^.*<body}m, "<body")
      .gsub(%r{</body>.*}m, "</body>"))).to be_equivalent_to xmlpp(word)
  end

  it "processes ordered list style" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="https://open.ribose.com/standards/rsd">
      <preface><foreword>
      <ol type="roman">
      <li><ol type="arabic">
      <li>A
      </ol>
      </ol>
      </foreword></preface>
      </mpfd-standard>
    INPUT

    output = xmlpp(<<~"OUTPUT")
      <body lang='en'>
        <div class='title-section'>
          <p> </p>
        </div>
        <br/>
        <div class='prefatory-section'>
          <p> </p>
        </div>
        <br/>
        <div class='main-section'>
          <br/>
          <div id='_c1225355-8d33-19c6-3887-a79d733035dd' class='TOC'>
            <h1 class='IntroTitle'>Table of contents</h1>
          </div>
          <br/>
          <div id='_ba5747d5-3022-1782-4e68-59c1d9bc210d'>
            <h1 class='ForewordTitle'>Foreword</h1>
            <div class='ol_wrap'>
              <ol type='i'>
                <li id='_bd9bb85b-d329-4d08-0dd9-b9547f4ff37c'>
                  <div class='ol_wrap'>
                    <ol type='1'>
                      <li id='_1b3f6f74-b4d7-b49f-74a6-2a9297ea7928'>A </li>
                    </ol>
                  </div>
                </li>
              </ol>
            </div>
          </div>
        </div>
      </body>
    OUTPUT

    expect(xmlpp(IsoDoc::MPFA::HtmlConvert.new({})
      .convert("test", present(input), true)
      .gsub(%r{^.*<body}m, "<body")
      .gsub(%r{</body>.*}m, "</body>"))).to be_equivalent_to output
  end

  it "skips 1. as section header if no title" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="https://open.ribose.com/standards/rsd">
      <sections><clause id="_introductory" container="true" obligation="normative"><title>Introductory</title><clause id="_138fe231-cdd1-4c51-9bdb-5c0a1e9af502" obligation="normative">
      <p id="_69e9c23c-86da-4d2a-8ed7-28843db8112a">Section 5(1) of the <link target="https://www.elegislation.gov.hk/hk/cap485">Mandatory Provident Fund Schemes Ordinance (“the Ordinance”)</link> provides for the exemption of the members of occupational retirement schemes and their employers from the operation of all, or any specified, provisions of <link target="https://www.elegislation.gov.hk/hk/cap485">the Ordinance</link>.</p>
      </clause>
      <clause id="_2" obligation="normative">
      <p id="_cfa1993e-1f37-4092-ab18-6d02b7908311">Section 16 of the <link target="https://www.elegislation.gov.hk/hk/cap485B">Mandatory Provident Fund Schemes (Exemption) Regulation (“the Exemption Regulation”)</link> sets out the detailed requirements with respect to the application for exemption of relevant ORSO registered schemes.</p>
      </clause>
      </sections>
      </mpfd-standard>
    INPUT

    output = xmlpp(<<~"OUTPUT")
      <?xml version='1.0'?>
      <mpfd-standard xmlns='https://open.ribose.com/standards/rsd' type='presentation'>
        <preface>
          <clause type='toc' id='_592b939f-58cc-3810-134c-af74e4d409c2' displayorder='1'>
            <fmt-title depth='1' id='_a07a78eb-257f-d33c-03db-019a03e83217'>Table of contents</fmt-title>
          </clause>
        </preface>
        <sections>
          <clause id='_introductory' container='true' obligation='normative' semx-id='_introductory' displayorder='2'>
            <title id='_0c64d2af-ec56-241e-cbfb-f23e0925efaf'>Introductory</title>
            <fmt-title depth='1' id='_a785399e-28ec-8d69-6190-19da1d685ef2'>
              <semx element='title' source='_0c64d2af-ec56-241e-cbfb-f23e0925efaf'>Introductory</semx>
            </fmt-title>
            <clause id='_138fe231-cdd1-4c51-9bdb-5c0a1e9af502' obligation='normative' semx-id='_138fe231-cdd1-4c51-9bdb-5c0a1e9af502' inline-header='true'>
              <fmt-title depth='1' id='_4e10dff2-e294-559d-70f1-d6a1099b9e6f'>
                <span class='fmt-caption-label'>
                  1
                  <span class='fmt-clause-delim'>.</span>
                </span>
              </fmt-title>
              <fmt-xref-label>Paragraph 1</fmt-xref-label>
              <p id='_69e9c23c-86da-4d2a-8ed7-28843db8112a' semx-id='_69e9c23c-86da-4d2a-8ed7-28843db8112a'>
                Section 5(1) of the 
                <link target='https://www.elegislation.gov.hk/hk/cap485' id='_e15bf3fd-be52-60fb-6e2f-40f0f012b531'>Mandatory Provident Fund Schemes Ordinance (&#x201c;the Ordinance&#x201d;)</link>
                <semx element='link' source='_e15bf3fd-be52-60fb-6e2f-40f0f012b531'>
                  <fmt-link target='https://www.elegislation.gov.hk/hk/cap485'>Mandatory Provident Fund Schemes Ordinance (&#x201c;the Ordinance&#x201d;)</fmt-link>
                </semx>
                 provides for the exemption of the members of occupational retirement
                schemes and their employers from the operation of all, or any
                specified, provisions of 
                <link target='https://www.elegislation.gov.hk/hk/cap485' id='_2b4eec36-4d07-d33e-7a56-35059904be6a'>the Ordinance</link>
                <semx element='link' source='_2b4eec36-4d07-d33e-7a56-35059904be6a'>
                  <fmt-link target='https://www.elegislation.gov.hk/hk/cap485'>the Ordinance</fmt-link>
                </semx>
                .
              </p>
            </clause>
            <clause id='_2' obligation='normative' semx-id='_2' inline-header='true'>
              <fmt-title depth='1' id='_b12556d9-a3c1-e06e-76fe-2296043370cb'>
                <span class='fmt-caption-label'>
                  2
                  <span class='fmt-clause-delim'>.</span>
                </span>
              </fmt-title>
              <fmt-xref-label>Paragraph 2</fmt-xref-label>
              <p id='_cfa1993e-1f37-4092-ab18-6d02b7908311' semx-id='_cfa1993e-1f37-4092-ab18-6d02b7908311'>
                Section 16 of the 
                <link target='https://www.elegislation.gov.hk/hk/cap485B' id='_519b190f-a2e3-c01b-17eb-3eb208c9d789'>
                  Mandatory Provident Fund Schemes (Exemption) Regulation (&#x201c;the
                  Exemption Regulation&#x201d;)
                </link>
                <semx element='link' source='_519b190f-a2e3-c01b-17eb-3eb208c9d789'>
                  <fmt-link target='https://www.elegislation.gov.hk/hk/cap485B'>
                    Mandatory Provident Fund Schemes (Exemption) Regulation
                    (&#x201c;the Exemption Regulation&#x201d;)
                  </fmt-link>
                </semx>
                 sets out the detailed requirements with respect to the application
                for exemption of relevant ORSO registered schemes.
              </p>
            </clause>
          </clause>
        </sections>
      </mpfd-standard>
    OUTPUT

    expect(xmlpp(
             IsoDoc::MPFA::PresentationXMLConvert.new({})
             .convert("test", input, true)
             .gsub(%r{^.*<localized-strings>.*</localized-strings>}m, ""),
           )).to be_equivalent_to output
  end

  it "do not skip 1. as section header if title" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="https://open.ribose.com/standards/rsd">
      <sections><clause id="_introductory" container="true" obligation="normative"><title>Introductory</title><clause id="_138fe231-cdd1-4c51-9bdb-5c0a1e9af502" obligation="normative"><title>Title</title>
      <p id="_69e9c23c-86da-4d2a-8ed7-28843db8112a">Section 5(1) of the <link target="https://www.elegislation.gov.hk/hk/cap485">Mandatory Provident Fund Schemes Ordinance (“the Ordinance”)</link> provides for the exemption of the members of occupational retirement schemes and their employers from the operation of all, or any specified, provisions of <link target="https://www.elegislation.gov.hk/hk/cap485">the Ordinance</link>.</p>
      </clause>
      <clause id="_2" obligation="normative">
      <p id="_cfa1993e-1f37-4092-ab18-6d02b7908311">Section 16 of the <link target="https://www.elegislation.gov.hk/hk/cap485B">Mandatory Provident Fund Schemes (Exemption) Regulation (“the Exemption Regulation”)</link> sets out the detailed requirements with respect to the application for exemption of relevant ORSO registered schemes.</p>
      </clause>
      </sections>
      </mpfd-standard>
    INPUT

    output = xmlpp(<<~"OUTPUT")
      <?xml version='1.0'?>
      <mpfd-standard xmlns='https://open.ribose.com/standards/rsd' type='presentation'>
        <preface>
          <clause type='toc' id='_592b939f-58cc-3810-134c-af74e4d409c2' displayorder='1'>
            <fmt-title depth='1' id='_a07a78eb-257f-d33c-03db-019a03e83217'>Table of contents</fmt-title>
          </clause>
        </preface>
        <sections>
          <clause id='_introductory' container='true' obligation='normative' semx-id='_introductory' displayorder='2'>
            <title id='_0c64d2af-ec56-241e-cbfb-f23e0925efaf'>Introductory</title>
            <fmt-title depth='1' id='_a785399e-28ec-8d69-6190-19da1d685ef2'>
              <semx element='title' source='_0c64d2af-ec56-241e-cbfb-f23e0925efaf'>Introductory</semx>
            </fmt-title>
            <clause id='_138fe231-cdd1-4c51-9bdb-5c0a1e9af502' obligation='normative' semx-id='_138fe231-cdd1-4c51-9bdb-5c0a1e9af502'>
              <title id='_a5c6fa0e-77d4-1746-288f-2d9c47f55cc5'>Title</title>
              <fmt-title depth='1' id='_b29ccde6-e4a0-cae6-73df-26d1097ae2a9'>
                <span class='fmt-caption-label'>
                  1
                  <span class='fmt-clause-delim'>.</span>
                </span>
                <span class='fmt-caption-delim'>
                  <tab/>
                </span>
                <semx element='title' source='_a5c6fa0e-77d4-1746-288f-2d9c47f55cc5'>Title</semx>
              </fmt-title>
              <fmt-xref-label>Paragraph 1</fmt-xref-label>
              <p id='_69e9c23c-86da-4d2a-8ed7-28843db8112a' semx-id='_69e9c23c-86da-4d2a-8ed7-28843db8112a'>
                Section 5(1) of the 
                <link target='https://www.elegislation.gov.hk/hk/cap485' id='_65f44d6c-50d2-7163-4e73-7d356370eda6'>Mandatory Provident Fund Schemes Ordinance (&#x201c;the Ordinance&#x201d;)</link>
                <semx element='link' source='_65f44d6c-50d2-7163-4e73-7d356370eda6'>
                  <fmt-link target='https://www.elegislation.gov.hk/hk/cap485'>Mandatory Provident Fund Schemes Ordinance (&#x201c;the Ordinance&#x201d;)</fmt-link>
                </semx>
                 provides for the exemption of the members of occupational retirement
                schemes and their employers from the operation of all, or any
                specified, provisions of 
                <link target='https://www.elegislation.gov.hk/hk/cap485' id='_758c4dc9-c6e9-31eb-187b-15989995f1de'>the Ordinance</link>
                <semx element='link' source='_758c4dc9-c6e9-31eb-187b-15989995f1de'>
                  <fmt-link target='https://www.elegislation.gov.hk/hk/cap485'>the Ordinance</fmt-link>
                </semx>
                .
              </p>
            </clause>
            <clause id='_2' obligation='normative' semx-id='_2' inline-header='true'>
              <fmt-title depth='1' id='_b12556d9-a3c1-e06e-76fe-2296043370cb'>
                <span class='fmt-caption-label'>
                  2
                  <span class='fmt-clause-delim'>.</span>
                </span>
              </fmt-title>
              <fmt-xref-label>Paragraph 2</fmt-xref-label>
              <p id='_cfa1993e-1f37-4092-ab18-6d02b7908311' semx-id='_cfa1993e-1f37-4092-ab18-6d02b7908311'>
                Section 16 of the 
                <link target='https://www.elegislation.gov.hk/hk/cap485B' id='_519b190f-a2e3-c01b-17eb-3eb208c9d789'>
                  Mandatory Provident Fund Schemes (Exemption) Regulation (&#x201c;the
                  Exemption Regulation&#x201d;)
                </link>
                <semx element='link' source='_519b190f-a2e3-c01b-17eb-3eb208c9d789'>
                  <fmt-link target='https://www.elegislation.gov.hk/hk/cap485B'>
                    Mandatory Provident Fund Schemes (Exemption) Regulation
                    (&#x201c;the Exemption Regulation&#x201d;)
                  </fmt-link>
                </semx>
                 sets out the detailed requirements with respect to the application
                for exemption of relevant ORSO registered schemes.
              </p>
            </clause>
          </clause>
        </sections>
      </mpfd-standard>
    OUTPUT

    expect(xmlpp(
             IsoDoc::MPFA::PresentationXMLConvert.new({})
             .convert("test", input, true)
             .gsub(%r{^.*<localized-strings>.*</localized-strings>}m, ""),
           )).to be_equivalent_to output
  end
end
