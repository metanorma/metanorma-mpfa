module Metanorma
  module MPFA
    class Converter
      MPFA_LOG_MESSAGES = {
        # rubocop:disable Naming/VariableNumber
        MPFA_1: { category: "Document Attributes",
                  error: "%s is not a recognised document type",
                  severity: 2 },
        MPFA_2: { category: "Document Attributes",
                  error: "%s is not a recognised status",
                  severity: 2 },
      }.freeze
      # rubocop:enable Naming/VariableNumber

      def log_messages
        super.merge(MPFA_LOG_MESSAGES)
      end
    end
  end
end
