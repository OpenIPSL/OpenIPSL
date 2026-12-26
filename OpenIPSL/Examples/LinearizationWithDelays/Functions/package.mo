within OpenIPSL.Examples.LinearizationWithDelays;
package Functions "Computations on linear models, used by the models, the analyses and the scripts (every tool)"
  extends Modelica.Icons.FunctionsPackage;
  annotation (Documentation(info="<html>
<p>
Small functions that use only the Modelica Standard Library: the eigenvalues of a state matrix with their frequency and damping
ratio (<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.modes\">modes</a>,
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.printModes\">printModes</a>), the position of a name in a
list (<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.indexOf\">indexOf</a>), and the states that are not
constant (<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.varyingStates\">varyingStates</a>,
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.countVarying\">countVarying</a>). To carry out an analysis,
start with <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Analysis\">Analysis</a>.
</p>
</html>"));
end Functions;
