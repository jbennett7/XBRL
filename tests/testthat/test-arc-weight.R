test_that("calculation arcs carry weight; other arcs get NA", {
    doc <- xbrlParse(test_path("fixtures/calc_weight.xml"))
    on.exit(.Call("xbrlFree", doc, PACKAGE = "XBRL"))

    calc <- .Call("xbrlProcessArcs", doc, "calculation", PACKAGE = "XBRL")
    expect_equal(calc$weight[calc$toElementId == "ex_Inflow"], "1.0")
    expect_equal(calc$weight[calc$toElementId == "ex_Outflow"], "-1.0")

    pres <- .Call("xbrlProcessArcs", doc, "presentation", PACKAGE = "XBRL")
    expect_true(all(is.na(pres$weight)))
})
