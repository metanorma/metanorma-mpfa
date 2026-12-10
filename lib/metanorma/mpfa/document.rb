# frozen_string_literal: true

require "metanorma-standoc"

module Metanorma
  module MPFA
    module Document
      autoload :Root, "metanorma/mpfa/document/root"
    end
  end
end

require "metanorma-core"

# The new HTML engine finds a flavor's document model and renderer through
# the metanorma-core flavor table. Without this entry a mpfa document
# cannot be rendered by the document engine at all.
if defined?(Metanorma::Core::Flavors)
  Metanorma::Core::Flavors.register(
    Metanorma::Core::Flavor.new(
      name: :mpfa,
      gem: "metanorma-mpfa",
      model_root: Metanorma::MPFA::Document::Root,
      pubid_module: nil,
      renderers: { html: lambda do |_document, **_options|
        Metanorma::Html::StandardRenderer
      end },
    ),
  )
end

# The flavor owns its HTML theme (themes/mpfa/theme.yaml).
begin
  require "metanorma/html"
  Metanorma::Html::Theme.register_themes_dir(File.expand_path("themes", __dir__))
rescue LoadError
  # metanorma-document is not available; the theme stays unregistered
end
