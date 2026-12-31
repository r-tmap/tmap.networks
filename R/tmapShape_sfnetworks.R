#' Implementation of tmapGetShapeMeta1 for sfnetwork
#' 
#' Implementation of tmapGetShapeMeta1 for sfnetwork
#' 
#' @method tmapGetShapeMeta1 sfnetwork
#' @import tmap
#' @return list used by tmap internally
#' @keywords internal
#' @export
tmapGetShapeMeta1.sfnetwork = function(shp, layer, o) {
	vars = unique(names(sfnetwork_attributes(shp)))
	list(vars = vars, dims = character(0), dims_vals = list())
}

# Remove the active geometry by name: it need not be the last attribute,
# and implicit edges do not have a geometry column.
sfnetwork_attributes = function(shp) {
	without_geometry = function(x) {
		geom = attr(x, "sf_column")
		if (!is.null(geom)) x[[geom]] = NULL
		x
	}
	attrs = c(without_geometry(igraph::vertex_attr(shp)),
	          without_geometry(igraph::edge_attr(shp)))
	# Keep a named list even for a network with only geometry.
	if (!length(attrs)) names(attrs) = character(0)
	attrs
}


#' Implementation of tmapSubsetShp for sfnetwork
#' 
#' Implementation of tmapSubsetShp for sfnetwork
#' 
#' @method tmapSubsetShp sfnetwork
#' @import tmap
#' @import sf
#' @keywords internal
#' @return list used by tmap internally
#' @export
tmapSubsetShp.sfnetwork = function(shp, vars) {
	# subset the original object by the variables that are used to create the tmap plot? Why: to reduce the object size/computation time of the next methods
	
	# for sfnetwork: to do
	shp
}

#' Implementation of tmapGetShapeMeta2 for sfnetwork
#' 
#' Implementation of tmapGetShapeMeta2 for sfnetwork
#' 
#' @method tmapGetShapeMeta2 sfnetwork
#' @import tmap
#' @keywords internal
#' @return list used by tmap internally
#' @export
tmapGetShapeMeta2.sfnetwork = function(shp, smeta, o) {
	smeta$vars_levs = lapply(sfnetwork_attributes(shp), get_fact_levels_na, o = o)
	smeta
}


#' Implementation of tmapShape for sfnetwork
#' 
#' Implementation of tmapShape for sfnetwork
#' 
#' @method tmapShape sfnetwork
#' @import tmap
#' @import data.table
#' @keywords internal
#' @return list used by tmap internally
#' @export
tmapShape.sfnetwork = function(shp, is.main, crs, bbox, unit, filter, layer, shp_name, smeta, o, tmf) {
	tmapID__ = NULL

	# the main method to process spatial objects
	# in tmap, the geometry is separated from the data
	
	# geometry: stored in an object called shapeTM, which contains:
	# - shp: for sf objects an sfc object, for stars an empty raster
	# - tmapID: id values, one for each spatial feature (so 1,...n)
	# - bbox
	
	# data: a data.table with two additional columns:
	# - tmapID__: the id that can be joined to the geometry tmapID
	# - sel__: a logical that determines if this feature is plotted (only relevant if filter from tm_shape is used)
	
	# for sfnetwork: the current rudimentary approach is to make one large sf object from nodes and edges, so basically a geometry collection with points and lines.
	
	shp = sfnetworks::to_spatial_explicit(shp)[[1]]
	
	
	if (!is.null(crs) && sf::st_crs(shp) != crs) {
		shp = sf::st_transform(shp, crs = crs)
	}
	
	
	nodes = sf::st_as_sf(shp, "nodes")
	edges = sf::st_as_sf(shp, "edges")
	
	geom_nodes = sf::st_geometry(nodes)
	geom_edges = sf::st_geometry(edges)
	
	N = length(geom_nodes)
	E = length(geom_edges)
	
	dt_nodes = as.data.table(sf::st_drop_geometry(nodes))
	if (nrow(dt_nodes) == 0) {
		dt_nodes = data.table(tmapID__ = 1L:N)
	} else {
		dt_nodes[, tmapID__ := 1L:N]
	}
	
	dt_edges = as.data.table(sf::st_drop_geometry(edges))
	if (nrow(dt_edges) == 0) {
		dt_edges = data.table(tmapID__ = (N + 1L):(N+E))
	} else {
		dt_edges[, tmapID__ := (N + 1L):(N+E)]
	}
	
	dt = rbind(dt_nodes, dt_edges, fill = T)
	sfc = c(geom_nodes, geom_edges)
	
	#############
	## below same as tmapShape.sf
	#############
	
	dtcols = copy(names(dt))
	
	#if (is.null(bbox)) bbox = sf::st_bbox(sfc)
	
	if (is.null(filter)) filter = rep(TRUE, nrow(dt))
	dt[, ':='(tmapID__ = 1L:nrow(dt), sel__ = filter)]
	
	tmap::make_by_vars(dt, tmf, smeta)


	type_ids = list(symbols = dt_nodes$tmapID__, lines = dt_edges$tmapID__)
	type_vars = list(symbols = names(dt_nodes), lines = names(dt_edges))
	
	shpTM = shapeTM(shp = sfc, tmapID = 1L:(length(sfc)), bbox = bbox)
	structure(list(shpTM = shpTM, dt = dt, is.main = is.main, dtcols = dtcols, shpclass = "sfc", bbox = bbox, unit = unit, shp_name = shp_name, smeta = smeta, type_ids = type_ids, type_vars = type_vars), class = "tmapShape")
}

