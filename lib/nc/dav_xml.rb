require 'nokogiri'

module Nc
  module DavXml
    DAV_NS  = 'DAV:'
    OC_NS   = 'http://owncloud.org/ns'
    NC_NS   = 'http://nextcloud.org/ns'

    # Standard WebDAV properties most callers want
    DEFAULT_FILE_PROPERTIES = %w[
      d:getlastmodified
      d:getetag
      d:getcontenttype
      d:getcontentlength
      d:resourcetype
      oc:id
      oc:fileid
      oc:size
      oc:permissions
      oc:favorite
      nc:has-preview
      nc:mount-type
      oc:owner-display-name
      oc:share-types
      nc:is-encrypted
    ].freeze

    TRASHBIN_PROPERTIES = %w[
      d:getlastmodified
      d:getetag
      d:getcontenttype
      d:getcontentlength
      d:resourcetype
      oc:id
      oc:fileid
      oc:size
      nc:trashbin-filename
      nc:trashbin-original-location
      nc:trashbin-deletion-time
    ].freeze

    VERSIONS_PROPERTIES = %w[
      d:getlastmodified
      d:getetag
      d:getcontenttype
      d:getcontentlength
      d:resourcetype
      oc:id
      oc:fileid
      oc:size
    ].freeze

    TAG_PROPERTIES = %w[
      oc:id
      oc:display-name
      oc:user-visible
      oc:user-assignable
      oc:can-assign
    ].freeze

    module_function

    # Build a PROPFIND XML request body
    def propfind_xml(properties = DEFAULT_FILE_PROPERTIES)
      builder = Nokogiri::XML::Builder.new(encoding: 'UTF-8') do |xml|
        xml.send('d:propfind', 'xmlns:d' => DAV_NS, 'xmlns:oc' => OC_NS, 'xmlns:nc' => NC_NS) do
          xml.send('d:prop') do
            properties.each do |prop|
              xml.send(prop)
            end
          end
        end
      end
      builder.to_xml
    end

    # Build a PROPPATCH XML request body
    def proppatch_xml(set_props: {}, remove_props: [])
      builder = Nokogiri::XML::Builder.new(encoding: 'UTF-8') do |xml|
        xml.send('d:propertyupdate', 'xmlns:d' => DAV_NS, 'xmlns:oc' => OC_NS, 'xmlns:nc' => NC_NS) do
          unless set_props.empty?
            xml.send('d:set') do
              xml.send('d:prop') do
                set_props.each do |prop, value|
                  xml.send(prop, value)
                end
              end
            end
          end
          unless remove_props.empty?
            xml.send('d:remove') do
              xml.send('d:prop') do
                remove_props.each { |prop| xml.send(prop) }
              end
            end
          end
        end
      end
      builder.to_xml
    end

    # Build a SEARCH XML request body (for find-by-criteria)
    def search_xml(search_query)
      builder = Nokogiri::XML::Builder.new(encoding: 'UTF-8') do |xml|
        xml.send('d:searchrequest', 'xmlns:d' => DAV_NS, 'xmlns:oc' => OC_NS, 'xmlns:nc' => NC_NS) do
          xml.send('d:basicsearch') do
            xml.send('d:select') do
              xml.send('d:prop') do
                DEFAULT_FILE_PROPERTIES.each { |p| xml.send(p) }
              end
            end
            xml.send('d:from') do
              xml.send('d:scope') do
                xml.send('d:href', search_query[:href] || '/files')
                xml.send('d:depth', search_query[:depth] || 'infinity')
              end
            end
            if search_query[:where]
              xml.send('d:where') do
                build_search_where(xml, search_query[:where])
              end
            end
          end
        end
      end
      builder.to_xml
    end

    # Build a REPORT XML for filtering files (favorites, recent, etc.)
    def report_xml(filter_rules, properties = DEFAULT_FILE_PROPERTIES)
      builder = Nokogiri::XML::Builder.new(encoding: 'UTF-8') do |xml|
        xml.send('oc:filter-files', 'xmlns:d' => DAV_NS, 'xmlns:oc' => OC_NS, 'xmlns:nc' => NC_NS) do
          xml.send('d:prop') do
            properties.each { |p| xml.send(p) }
          end
          xml.send('oc:filter-rules') do
            filter_rules.each do |rule, value|
              xml.send(rule, value)
            end
          end
        end
      end
      builder.to_xml
    end

    # Parse a 207 Multistatus XML response into an array of hashes.
    # Each hash has :href and :properties keys.
    def parse_multistatus(xml_body)
      doc = Nokogiri::XML(xml_body)
      doc.remove_namespaces!

      doc.xpath('//response').map do |response_node|
        href = response_node.at_xpath('href')&.text
        props = {}

        response_node.xpath('propstat').each do |propstat|
          status = propstat.at_xpath('status')&.text || ''
          next unless status.include?('200')

          propstat.at_xpath('prop')&.children&.each do |prop_node|
            next if prop_node.text? && prop_node.text.strip.empty?

            name = prop_node.name
            # Handle resourcetype specially
            if name == 'resourcetype'
              props[name] = prop_node.children.any? { |c| c.name == 'collection' } ? 'collection' : 'file'
            elsif prop_node.children.length > 1 || (prop_node.children.length == 1 && !prop_node.children.first.text?)
              # Complex element — return child elements as array
              props[name] = prop_node.children.reject { |c| c.text? && c.text.strip.empty? }.map do |child|
                { name: child.name, value: child.text.strip }
              end
            else
              props[name] = prop_node.text.strip
            end
          end
        end

        { href: href, properties: props }
      end
    end

    # Build a LOCK XML body
    def lock_xml(owner: nil, scope: 'exclusive', type: 'write')
      builder = Nokogiri::XML::Builder.new(encoding: 'UTF-8') do |xml|
        xml.send('d:lockinfo', 'xmlns:d' => DAV_NS) do
          xml.send('d:lockscope') { xml.send("d:#{scope}") }
          xml.send('d:locktype') { xml.send("d:#{type}") }
          xml.send('d:owner') { xml.send('d:href', owner) } if owner
        end
      end
      builder.to_xml
    end

    def build_search_where(xml, where)
      where.each do |operator, operands|
        xml.send("d:#{operator}") do
          if operands.is_a?(Array)
            operands.each { |op| build_search_where(xml, op) }
          elsif operands.is_a?(Hash)
            operands.each do |key, value|
              xml.send("d:#{key}", value)
            end
          end
        end
      end
    end
  end
end
