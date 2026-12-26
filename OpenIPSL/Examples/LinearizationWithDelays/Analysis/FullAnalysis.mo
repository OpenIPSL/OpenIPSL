within OpenIPSL.Examples.LinearizationWithDelays.Analysis;
function FullAnalysis "Dymola only: linearize a plant and write the full analysis of Modelica_LinearSystems2, without its constant states"
  extends Modelica.Icons.Function;
  input String plantModel="OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay" "Nonlinear plant to linearize";
  input String fileName="PlantPadeDelay_analysis.html" "Name of the HTML report, written in the working directory";
  output String filePath "Full path of the report";
protected
  Modelica_LinearSystems2.StateSpace ss=Modelica_LinearSystems2.ModelAnalysis.Linearize(plantModel) "Linear model of the plant";
  Integer keep[:]=Functions.varyingStates(ss.A, ss.B) "States that are not constant";
  Modelica_LinearSystems2.StateSpace ssVarying=Modelica_LinearSystems2.StateSpace(
    A=ss.A[keep, keep],
    B=ss.B[keep, :],
    C=ss.C[:, keep],
    D=ss.D,
    uNames=ss.uNames,
    yNames=ss.yNames,
    xNames=ss.xNames[keep]) "Linear model without the constant states";
algorithm
  Modelica.Utilities.Streams.print("Linearized " + plantModel + ": " + String(size(ss.A, 1)) + " states, of which "
    + String(size(ss.A, 1) - size(keep, 1)) + " constant (rows of A and B zero) are left out of the analysis.");
  filePath := Modelica_LinearSystems2.StateSpace.Analysis.analysis(ssVarying, fileName=fileName,
    systemName=plantModel, description="Linearized at the initial operating point; constant states left out.");
  annotation (__Dymola_interactive=true, Documentation(info="<html>
<p>
<strong>Dymola only</strong>: this function uses the library
<a href=\"modelica://Modelica_LinearSystems2\">Modelica_LinearSystems2</a>, shipped with Dymola.
</p>
<p>
It does what <code>Modelica_LinearSystems2.ModelAnalysis.FullAnalysis</code> does - linearize the plant and write a
report with the eigenvalues, their damping and the states they involve, the invariant zeros, controllability and
observability, and plots of the poles and zeros and of the step and frequency responses - but leaves out the states whose
rows of <code>A</code> and <code>B</code> are zero
(<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.varyingStates\">varyingStates</a>): in
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\">PlantPadeDelay</a>, the three states of the
infinite bus and two of the power block of GGOV1, so the report covers 16 of its 21 states. With the three of the infinite
bus, <code>FullAnalysis</code> of Modelica_LinearSystems2 3.0.1 stops with &quot;Failed to expand 0.0/0.0&quot; (Dymola
2026x Refresh 1; <a href=\"https://github.com/modelica/Modelica_LinearSystems2/issues/275\">Modelica_LinearSystems2 issue #275</a>). The deviations of such states stay at zero, so leaving them out changes no other eigenvalue.
</p>
<p>
The column <em>freq.</em> of the report is the undamped natural frequency <code>|&lambda;|/(2&pi;)</code>: 0.989 Hz for the
electromechanical mode of PlantPadeDelay, whose damped frequency <code>|&omega;|/(2&pi;)</code>, given by
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.printModes\">printModes</a> and the tables of this
package, is 0.981 Hz.
</p>
<p>
To run it, right-click on the function in the package browser, select <em>Call Function...</em> and click <em>OK</em>,
or type in the command line:
</p>
<blockquote><pre>
OpenIPSL.Examples.LinearizationWithDelays.Analysis.FullAnalysis();
</pre></blockquote>
<p>
Use it on <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\">PlantPadeDelay</a> (the default)
or on another model that Dymola can linearize: not on a partial model such as
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.BaseClasses.PartialPlant\">BaseClasses.PartialPlant</a>,
and not on <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantFixedDelay\">PlantFixedDelay</a>, whose
fixed delay has no finite-dimensional state-space form.
</p>
</html>"));
end FullAnalysis;
