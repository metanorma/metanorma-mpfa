require "metanorma-standoc"

module Metanorma
  module MPFA
    class Cleanup < Standoc::Cleanup
      def sections_cleanup(xml)
        super
        xml.xpath("//*[@inline-header]").each do |h|
          h.delete("inline-header")
        end
        xml.xpath("//*[@guidance]").each do |h|
          c = h.xpath("./preceding-sibling::clause")
          c.empty? and next
          c.last.add_child h.remove
        end
      end

      def make_preface(xml, sect)
        if xml.at("//foreword | //introduction | //terms | //acknowledgements |" \
                  "//abstract[not(ancestor::bibitem)] | //clause[@preface]")
          preface = sect.add_previous_sibling("<preface/>").first
          move_sections_into_preface(xml, preface)
        end
        make_abstract(xml, sect)
      end

      def move_sections_into_preface(xml, preface)
        f = xml.at("//foreword") and to_preface(preface, f)
        f = xml.at("//introduction") and to_preface(preface, f)
        f = xml.at("//sections/clause[descendant::terms]") || xml.at("//terms")
        f and to_preface(preface, f)
        move_clauses_into_preface(xml, preface)
        f = xml.at("//acknowledgements") and to_preface(preface, f)
      end
    end
  end
end
