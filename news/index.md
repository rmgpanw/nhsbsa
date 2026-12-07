# Changelog

## nhsbsa (development version)

## nhsbsa 0.1.1

- [`nhsbsa_datastore_search_sql()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_datastore_search_sql.md)
  now returns results with more than 32,000 rows. The portal does not
  send such results back directly; it saves them to temporary files and
  returns links. These files are now downloaded and read, with every
  column returned as text
  ([\#6](https://github.com/rmgpanw/nhsbsa/issues/6)).

## nhsbsa 0.1.0

CRAN release: 2026-08-07

- Initial release: a low-level client for the NHS Business Services
  Authority (NHSBSA) Open Data Portal, a CKAN data catalogue.
- Dataset endpoints:
  [`nhsbsa_package_list()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_package_list.md),
  [`nhsbsa_package_show()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_package_show.md)
  and
  [`nhsbsa_package_search()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_package_search.md).
- Resource endpoints and file download:
  [`nhsbsa_resource_show()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_resource_show.md),
  [`nhsbsa_list_resources()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_list_resources.md)
  and
  [`nhsbsa_download_resource()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_download_resource.md).
- Datastore row queries:
  [`nhsbsa_datastore_search()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_datastore_search.md)
  and
  [`nhsbsa_datastore_search_sql()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_datastore_search_sql.md).
- Catalogue listings:
  [`nhsbsa_organization_list()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_organization_list.md),
  [`nhsbsa_group_list()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_group_list.md)
  and
  [`nhsbsa_tag_list()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_tag_list.md).
- [`nhsbsa_package_show()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_package_show.md),
  [`nhsbsa_resource_show()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_resource_show.md)
  and
  [`nhsbsa_package_search()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_package_search.md)
  return classed lists with tidy
  [`print()`](https://rdrr.io/r/base/print.html) methods, and
  [`tibble::as_tibble()`](https://tibble.tidyverse.org/reference/as_tibble.html)
  methods that turn a dataset into its resources and a search into one
  row per dataset.
