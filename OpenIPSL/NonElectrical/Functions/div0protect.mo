within OpenIPSL.NonElectrical.Functions;
function div0protect "Division avoiding 0 by replacing b with eps if requried"
  extends Modelica.Icons.Function;
  import eps=Modelica.Constants.small;

  // Public variables
  input Real a "Dividend";
  input Real b "Divisor";
  output Real c "Quotient";

algorithm
 c := a/(if b < 0 then min(b, -eps) else max(b, eps));

  annotation (
    Documentation(info="<html>
<p>This function computes <code>c = a/b</code> without dividing by zero. A divisor whose magnitude is below
<code>eps</code> (<code>Modelica.Constants.small</code>) is replaced by <code>eps</code> with the divisor's sign:</p>
<ul>
<li><code>b = 0</code> and <code>0 &lt; b &lt; eps</code> give <code>c = a/eps</code>;</li>
<li><code>-eps &lt; b &lt; 0</code> gives <code>c = -a/eps</code>;</li>
<li>every other divisor, negative ones included, gives <code>c = a/b</code>.</li>
</ul>
</html>", revisions="<html>
<ul>
<li>2026-12-29: a negative divisor keeps its sign. Before, every divisor below <code>eps</code> was replaced by
<code>eps</code>, so that a negative divisor gave <code>a/eps</code> instead of <code>a/b</code>.</li>
</ul>
</html>"));
end div0protect;
