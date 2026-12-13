within OpenIPSL.Examples.LinearizationWithDelays;
package Analysis "Dymola only: the analyses of the application case, each in one function call"
  extends Modelica.Icons.FunctionsPackage;
  annotation (Documentation(info="<html>
<p>
Functions to call (right-click, <em>Call Function...</em>), each of which carries out one analysis of the application case from
the linearization to the plots or the report:
</p>
<ul>
<li><a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Analysis.LinearizeAndCompare\">LinearizeAndCompare</a>: the
linear model against the nonlinear plants;</li>
<li><a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Analysis.DeadbandStudy\">DeadbandStudy</a>: the plant with and
without a deadband in its governor;</li>
<li><a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Analysis.FullAnalysis\">FullAnalysis</a>: the report of
Modelica_LinearSystems2.</li>
</ul>
<p>
They need Dymola and the library Modelica_LinearSystems2 that it ships. In OpenModelica and System Modeler the scripts and
notebooks take their place (see the <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme\">Readme</a>). The
computations they share are in
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions\">Functions</a>.
</p>
</html>"));
end Analysis;
