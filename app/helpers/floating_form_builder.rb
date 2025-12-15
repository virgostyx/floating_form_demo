# frozen_string_literal: true

class FloatingFormBuilder < ActionView::Helpers::FormBuilder
  # Méthode générique pour les champs texte
  def floating_field(attribute, field_type: :text_field, label: nil, required: false, **options)
    label_text = label || attribute.to_s.humanize

    input_classes = "block w-full px-3 pt-6 pb-2 text-gray-900 bg-transparent border border-gray-300 rounded-lg appearance-none focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent peer"
    input_classes += " #{options.delete(:class)}" if options[:class]

    label_classes = "absolute text-gray-500 duration-300 transform -translate-y-3 scale-75 top-4 left-3 z-10 origin-[0] peer-placeholder-shown:scale-100 peer-placeholder-shown:translate-y-0 peer-focus:scale-75 peer-focus:-translate-y-3 peer-focus:text-blue-600"

    # Ajouter la classe d'erreur si nécessaire
    if @object.errors[attribute].any?
      input_classes += " border-red-500 focus:ring-red-500"
      label_classes += " text-red-600"
    end

    @template.content_tag :div, class: "relative mb-6", data: { controller: "floating-label" } do
      field = send(field_type, attribute,
                   options.merge(
                     data: {
                       floating_label_target: "input",
                       action: "focus->floating-label#focus blur->floating-label#blur input->floating-label#checkValue"
                     },
                     class: input_classes,
                     placeholder: " "
                   )
      )

      label_tag = @template.label_tag(
        "#{@object_name}_#{attribute}",
        "#{label_text}#{'<span class="text-red-500"> *</span>'.html_safe if required}".html_safe,
        data: { floating_label_target: "label" },
        class: label_classes
      )

      error_message = if @object.errors[attribute].any?
                        @template.content_tag(:p, @object.errors[attribute].first, class: "mt-1 text-sm text-red-600")
                      end

      field + label_tag + (error_message || "").html_safe
    end
  end

  # Méthodes spécifiques pour chaque type de champ
  def floating_text_field(attribute, **options)
    floating_field(attribute, field_type: :text_field, **options)
  end

  def floating_email_field(attribute, **options)
    floating_field(attribute, field_type: :email_field, **options)
  end

  def floating_password_field(attribute, **options)
    label_text = options.delete(:label) || attribute.to_s.humanize
    required = options.delete(:required) || false

    input_classes = "block w-full px-3 pt-6 pb-2 pr-12 text-gray-900 bg-transparent border border-gray-300 rounded-lg appearance-none focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent peer"
    input_classes += " #{options.delete(:class)}" if options[:class]

    label_classes = "absolute text-gray-500 duration-300 transform -translate-y-3 scale-75 top-4 left-3 z-10 origin-[0] peer-placeholder-shown:scale-100 peer-placeholder-shown:translate-y-0 peer-focus:scale-75 peer-focus:-translate-y-3 peer-focus:text-blue-600"

    # Ajouter la classe d'erreur si nécessaire
    if @object.errors[attribute].any?
      input_classes += " border-red-500 focus:ring-red-500"
      label_classes += " text-red-600"
    end

    @template.content_tag :div, class: "relative mb-6", data: { controller: "floating-label password-toggle" } do
      field = password_field(attribute,
                             options.merge(
                               data: {
                                 floating_label_target: "input",
                                 password_toggle_target: "input",
                                 action: "focus->floating-label#focus blur->floating-label#blur input->floating-label#checkValue"
                               },
                               class: input_classes,
                               placeholder: " "
                             )
      )

      label_tag = @template.label_tag(
        "#{@object_name}_#{attribute}",
        "#{label_text}#{'<span class="text-red-500"> *</span>'.html_safe if required}".html_safe,
        data: { floating_label_target: "label" },
        class: label_classes
      )

      # Bouton toggle pour afficher/masquer le mot de passe
      toggle_button = @template.content_tag :button,
                                            type: "button",
                                            class: "absolute inset-y-0 right-0 flex items-center pr-3 text-gray-600 hover:text-gray-800 focus:outline-none",
                                            data: { action: "click->password-toggle#toggle", password_toggle_target: "icon" } do
        # Icône œil par défaut (password caché)
        '<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/>
      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/>
    </svg>'.html_safe
      end

      error_message = if @object.errors[attribute].any?
                        @template.content_tag(:p, @object.errors[attribute].first, class: "mt-1 text-sm text-red-600")
                      end

      field + label_tag + toggle_button + (error_message || "").html_safe
    end
  end

  def floating_number_field(attribute, **options)
    floating_field(attribute, field_type: :number_field, **options)
  end

  def floating_telephone_field(attribute, **options)
    floating_field(attribute, field_type: :telephone_field, **options)
  end

  def floating_url_field(attribute, **options)
    floating_field(attribute, field_type: :url_field, **options)
  end

  def floating_date_field(attribute, **options)
    floating_field(attribute, field_type: :date_field, **options)
  end

  # Select avec floating label
  def floating_select(attribute, choices = nil, select_options = {}, html_options = {})
    label_text = html_options.delete(:label) || attribute.to_s.humanize
    required = html_options.delete(:required) || false
    include_blank = select_options[:include_blank] || "Sélectionner..."

    select_classes = "block w-full px-3 pt-6 pb-2 text-gray-900 bg-white border border-gray-300 rounded-lg appearance-none focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent peer"
    select_classes += " #{html_options.delete(:class)}" if html_options[:class]

    label_classes = "absolute text-gray-500 duration-300 transform -translate-y-3 scale-75 top-4 left-3 z-10 origin-[0] peer-focus:scale-75 peer-focus:-translate-y-3 peer-focus:text-blue-600 floating"

    if @object.errors[attribute].any?
      select_classes += " border-red-500 focus:ring-red-500"
      label_classes += " text-red-600"
    end

    @template.content_tag :div, class: "relative mb-6", data: { controller: "floating-label" } do
      select_field = select(
        attribute,
        choices,
        select_options.merge(include_blank: include_blank),
        html_options.merge(
          data: {
            floating_label_target: "input",
            action: "focus->floating-label#focus blur->floating-label#blur change->floating-label#checkValue"
          },
          class: select_classes
        )
      )

      label_tag = @template.label_tag(
        "#{@object_name}_#{attribute}",
        "#{label_text}#{'<span class="text-red-500"> *</span>'.html_safe if required}".html_safe,
        data: { floating_label_target: "label" },
        class: label_classes
      )

      dropdown_icon = @template.content_tag :div, class: "pointer-events-none absolute inset-y-0 right-0 flex items-center px-2 text-gray-700" do
        '<svg class="fill-current h-4 w-4" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20"><path d="M9.293 12.95l.707.707L15.657 8l-1.414-1.414L10 10.828 5.757 6.586 4.343 8z"/></svg>'.html_safe
      end

      error_message = if @object.errors[attribute].any?
                        @template.content_tag(:p, @object.errors[attribute].first, class: "mt-1 text-sm text-red-600")
                      end

      select_field + label_tag + dropdown_icon + (error_message || "").html_safe
    end
  end

  # Collection select avec floating label
  def floating_collection_select(attribute, collection, value_method, text_method, select_options = {}, html_options = {})
    label_text = html_options.delete(:label) || attribute.to_s.humanize
    required = html_options.delete(:required) || false
    include_blank = select_options[:include_blank] || "Sélectionner..."

    select_classes = "block w-full px-3 pt-6 pb-2 text-gray-900 bg-white border border-gray-300 rounded-lg appearance-none focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent peer"
    select_classes += " #{html_options.delete(:class)}" if html_options[:class]

    label_classes = "absolute text-gray-500 duration-300 transform -translate-y-3 scale-75 top-4 left-3 z-10 origin-[0] peer-focus:scale-75 peer-focus:-translate-y-3 peer-focus:text-blue-600 floating"

    if @object.errors[attribute].any?
      select_classes += " border-red-500 focus:ring-red-500"
      label_classes += " text-red-600"
    end

    @template.content_tag :div, class: "relative mb-6", data: { controller: "floating-label" } do
      select_field = collection_select(
        attribute,
        collection,
        value_method,
        text_method,
        select_options.merge(include_blank: include_blank),
        html_options.merge(
          data: {
            floating_label_target: "input",
            action: "focus->floating-label#focus blur->floating-label#blur change->floating-label#checkValue"
          },
          class: select_classes
        )
      )

      label_tag = @template.label_tag(
        "#{@object_name}_#{attribute}",
        "#{label_text}#{'<span class="text-red-500"> *</span>'.html_safe if required}".html_safe,
        data: { floating_label_target: "label" },
        class: label_classes
      )

      dropdown_icon = @template.content_tag :div, class: "pointer-events-none absolute inset-y-0 right-0 flex items-center px-2 text-gray-700" do
        '<svg class="fill-current h-4 w-4" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20"><path d="M9.293 12.95l.707.707L15.657 8l-1.414-1.414L10 10.828 5.757 6.586 4.343 8z"/></svg>'.html_safe
      end

      error_message = if @object.errors[attribute].any?
                        @template.content_tag(:p, @object.errors[attribute].first, class: "mt-1 text-sm text-red-600")
                      end

      select_field + label_tag + dropdown_icon + (error_message || "").html_safe
    end
  end

  # Textarea avec floating label
  def floating_text_area(attribute, **options)
    label_text = options.delete(:label) || attribute.to_s.humanize
    required = options.delete(:required) || false
    rows = options.delete(:rows) || 4

    textarea_classes = "block w-full px-3 pt-6 pb-2 text-gray-900 bg-transparent border border-gray-300 rounded-lg appearance-none focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent peer resize-none"
    textarea_classes += " #{options.delete(:class)}" if options[:class]

    label_classes = "absolute text-gray-500 duration-300 transform -translate-y-3 scale-75 top-4 left-3 z-10 origin-[0] peer-placeholder-shown:scale-100 peer-placeholder-shown:translate-y-0 peer-focus:scale-75 peer-focus:-translate-y-3 peer-focus:text-blue-600"

    if @object.errors[attribute].any?
      textarea_classes += " border-red-500 focus:ring-red-500"
      label_classes += " text-red-600"
    end

    @template.content_tag :div, class: "relative mb-6", data: { controller: "floating-label" } do
      textarea = text_area(
        attribute,
        options.merge(
          data: {
            floating_label_target: "input",
            action: "focus->floating-label#focus blur->floating-label#blur input->floating-label#checkValue"
          },
          class: textarea_classes,
          rows: rows,
          placeholder: " "
        )
      )

      label_tag = @template.label_tag(
        "#{@object_name}_#{attribute}",
        "#{label_text}#{'<span class="text-red-500"> *</span>'.html_safe if required}".html_safe,
        data: { floating_label_target: "label" },
        class: label_classes
      )

      error_message = if @object.errors[attribute].any?
                        @template.content_tag(:p, @object.errors[attribute].first, class: "mt-1 text-sm text-red-600")
                      end

      textarea + label_tag + (error_message || "").html_safe
    end
  end
end