module GTD
  module Action
    module Names
      # Todoist shows projects as "#Name" and users type them that way;
      # match ignoring the hash prefix, surrounding whitespace, and case.
      def self.normalize(name)
        name.to_s.sub(/\A#+/, '').strip.downcase
      end

      def self.find(items, name)
        target = normalize(name)
        items.find { |item| normalize(item['name']) == target }
      end
    end
  end
end
