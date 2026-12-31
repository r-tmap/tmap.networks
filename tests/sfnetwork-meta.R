library(tmap.networks)

# Attributes added after the geometry must keep their own facet levels.
nodes = sf::st_sf(point = sf::st_sfc(sf::st_point(c(0, 0)),
                                     sf::st_point(c(1, 0)),
                                     sf::st_point(c(1, 1)), crs = 3857))
edges = data.frame(from = c(1L, 2L), to = c(2L, 3L))
net = sfnetworks::sfnetwork(nodes, edges, directed = FALSE)
explicit = sfnetworks::to_spatial_explicit(net)[[1]]
node_class = factor(c("a", NA, "b"), levels = c("b", "a", "unused"))
edge_class = factor(c("path", "road"))
o = list(drop.empty.facets = TRUE, drop.NA.facets = FALSE,
         na.text = "missing", facet_levels.max = 9)

for (shp in list(net, explicit)) {
    empty = tmap::tmapGetShapeMeta1(shp, NULL, o)
    stopifnot(identical(empty$vars, character(0)),
              identical(names(tmap::tmapGetShapeMeta2(shp, empty, o)$vars_levs), character(0)))

    shp = igraph::set_vertex_attr(shp, "kind", value = node_class)
    shp = igraph::set_edge_attr(shp, "kind", value = edge_class)
    shp = igraph::set_edge_attr(shp, "number", value = 1:2)

    meta = tmap::tmapGetShapeMeta1(shp, NULL, o)
    stopifnot(identical(meta$vars, c("kind", "number")))
    levs = tmap::tmapGetShapeMeta2(shp, meta, o)$vars_levs
    stopifnot(identical(names(levs), c("kind", "kind", "number")),
              identical(levs[[1]], tmap::get_fact_levels_na(node_class, o)),
              identical(levs[[2]], tmap::get_fact_levels_na(edge_class, o)),
              identical(levs[[3]], tmap::get_fact_levels_na(1:2, o)))
}
