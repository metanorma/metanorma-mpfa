require "spec_helper"

RSpec.describe IsoDoc::MPFA do
  it "processes pre" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="https://open.ribose.com/standards/rsd">
        <preface>
          <foreword>
            <pre>ABC</pre>
          </foreword>
        </preface>
      </mpfd-standard>
    INPUT

    output = xmlpp(<<~"OUTPUT")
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
          <div id='_c1225355-8d33-19c6-3887-a79d733035dd' class='TOC'>
            <p class='zzContents'>Table of contents</p>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='_f936c2f6-af5f-aacf-bf57-ca5305776e78'>
            <h1 class='ForewordTitle'>Foreword</h1>
            <pre>ABC</pre>
          </div>
          <p> </p>
        </div>
        <p class='section-break'>
          <br clear='all' class='section'/>
        </p>
        <div class='WordSection3'/>
      </body>
    OUTPUT

    expect(xmlpp(IsoDoc::MPFA::WordConvert.new({})
      .convert("test", present(input), true)
      .gsub(%r{^.*<body}m, "<body")
      .gsub(%r{</body>.*}m, "</body>"))).to be_equivalent_to output
  end

  it "processes keyword" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="https://open.ribose.com/standards/rsd">
        <preface>
          <foreword>
            <keyword>ABC</keyword>
          </foreword>
        </preface>
      </mpfd-standard>
    INPUT

    output = xmlpp(<<~"OUTPUT")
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
          <div id='_c1225355-8d33-19c6-3887-a79d733035dd' class='TOC'>
            <p class='zzContents'>Table of contents</p>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='_f936c2f6-af5f-aacf-bf57-ca5305776e78'>
            <h1 class='ForewordTitle'>Foreword</h1>
            <span class='keyword'>ABC</span>
          </div>
          <p> </p>
        </div>
        <p class='section-break'>
          <br clear='all' class='section'/>
        </p>
        <div class='WordSection3'/>
      </body>
    OUTPUT

    expect(xmlpp(IsoDoc::MPFA::WordConvert.new({})
      .convert("test", present(input), true)
      .gsub(%r{^.*<body}m, "<body")
      .gsub(%r{</body>.*}m, "</body>"))).to be_equivalent_to output
  end

  it "processes ordered list style" do
    input = <<~"INPUT"
      <mpfd-standard xmlns="https://open.ribose.com/standards/rsd">
        <preface>
          <foreword>
          <ol type="roman">
            <li>
            <ol type="arabic">
              <li>A
            </ol>
          </ol>
          </foreword>
        </preface>
      </mpfd-standard>
    INPUT

    output = xmlpp(<<~"OUTPUT")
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
          <div id='_c1225355-8d33-19c6-3887-a79d733035dd' class='TOC'>
            <p class='zzContents'>Table of contents</p>
          </div>
          <p class='page-break'>
            <br clear='all' style='mso-special-character:line-break;page-break-before:always'/>
          </p>
          <div id='_1983223f-6793-0a49-7bb9-45822dc7487b'>
            <h1 class='ForewordTitle'>Foreword</h1>
            <div class='ol_wrap'>
              <ol type='i'>
                <li id='_a13cca7a-ca48-da40-5ec3-4af4e7e08309'>
                  <div class='ol_wrap'>
                    <ol type='1'>
                      <li id='_2ff591be-f45f-bbab-27d3-f892c2740910'>A </li>
                    </ol>
                  </div>
                </li>
              </ol>
            </div>
          </div>
          <p> </p>
        </div>
        <p class='section-break'>
          <br clear='all' class='section'/>
        </p>
        <div class='WordSection3'/>
      </body>
    OUTPUT

    expect(xmlpp(IsoDoc::MPFA::WordConvert.new({})
      .convert("test", present(input), true)
      .gsub(%r{^.*<body}m, "<body")
      .gsub(%r{</body>.*}m, "</body>"))).to be_equivalent_to output
  end
end
