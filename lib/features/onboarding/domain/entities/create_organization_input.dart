class CreateOrganizationInput {
  const CreateOrganizationInput({
    required this.name,
    required this.slug,
    this.description,
    required this.contactEmail,
    required this.country,
    required this.timezone,
  });

  final String name;
  final String slug;
  final String? description;
  final String contactEmail;
  final String country;
  final String timezone;
}
