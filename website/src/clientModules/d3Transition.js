// Mermaid calls selection.transition() in its tooltip handlers but only imports `select`
// from d3, which is marked side-effect free, so the bundler drops d3-transition and the
// method is never added. Importing it here keeps it in the bundle.
import 'd3-transition';
