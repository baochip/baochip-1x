// Workaround for HollowMan6/mdbook-pdf#78: mdbook 0.5's print.html calls
// window.print() on load, which makes Chrome >=159 report "Page is already
// being printed" and fail mdbook-pdf's CDP Page.printToPDF call.
if (window.location.pathname.endsWith("/print.html")) {
    window.print = () => {};
}
