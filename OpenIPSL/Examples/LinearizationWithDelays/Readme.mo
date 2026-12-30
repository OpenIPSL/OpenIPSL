within OpenIPSL.Examples.LinearizationWithDelays;
package Readme "Read me first: linearization of models with delays, in Dymola, OpenModelica and System Modeler"
  extends Modelica.Icons.Information;

  class Dymola "Dymola"
    extends Modelica.Icons.Information;
    annotation (DocumentationClass=true, Documentation(info="<html>
<h4>The application case in Dymola</h4>
<p>
Tested with Dymola 2026x Refresh 1, with the Modelica_LinearSystems2 library that it ships (used only by steps 4, 5 and 7).
</p>
<p><strong>1. Compare the two variants in time simulation.</strong>
Open <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.CompareDelayVariants\">CompareDelayVariants</a>,
simulate it (Simulation tab, Simulate), and plot <code>plantFixedDelay.PMECH</code> and <code>plantPadeDelay.PMECH</code>,
then the differences <code>dPMECH.y</code>, <code>dSPEED.y</code> and <code>dPELEC.y</code>.</p>

<p><strong>2. Linearize the plant with the Pade approximation.</strong>
Select <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\">PlantPadeDelay</a> and use the
command Simulation &gt; Linearize, or type in the command window</p>
<blockquote><pre>
linearizeModel(\"OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\", resultFile=\"dslin\");
</pre></blockquote>
<p>
Dymola linearizes at the initial values and writes <code>dslin.mat</code> in the working directory: the matrix
<code>ABCD = [A, B; C, D]</code>, the number of states <code>nx</code> and the names of the states, inputs and outputs
<code>xuyName</code> (Dymola User Manual, section &quot;Simulation &gt; Linearize&quot;). The input is <code>dP</code>, the outputs
<code>SPEED</code>, <code>PMECH</code> and <code>PELEC</code> in the order of their declaration. Read the state matrix and
list its modes with</p>
<blockquote><pre>
ABCD = DataFiles.readMATmatrix(\"dslin.mat\", \"ABCD\");
OpenIPSL.Examples.LinearizationWithDelays.Functions.printModes(ABCD[1:22, 1:22]);
</pre></blockquote>
<p>The electromechanical mode is at 0.981 Hz with a damping ratio of 0.128 (the table of
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Data.PlantPadeDelayLinear\">Data.PlantPadeDelayLinear</a>).</p>

<p><strong>3. Try the plant with the fixed delay.</strong> The same command on
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantFixedDelay\">PlantFixedDelay</a> fails, and
<code>dslog.txt</code> says why: &quot;A model using delay is linearized; the results would not be correct.&quot;</p>

<p><strong>4. Compare the linear model with the nonlinear plants.</strong>
Simulate <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinear\">LinearVsNonlinear</a>, which uses
the stored record, or let the function
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Analysis.LinearizeAndCompare\">Analysis.LinearizeAndCompare</a>
do steps 2 and 4 at once: in the package browser, right-click it and choose Call Function, or type</p>
<blockquote><pre>
OpenIPSL.Examples.LinearizationWithDelays.Analysis.LinearizeAndCompare();
</pre></blockquote>
<p>
It linearizes the plant with <code>Modelica_LinearSystems2.ModelAnalysis.Linearize</code>, prints the modes, simulates
<code>LinearVsNonlinear</code> with the matrices just obtained (they replace those of the record through the initial values of
the simulation), and plots SPEED, PMECH and PELEC of the three models. Its inputs select another plant, another comparison
model, or the stored record. The plant may declare its outputs in any order, since they are matched by name; a comparison
model must list the outputs of its record <code>linearData</code> in the order of the stored record (SPEED, PMECH, PELEC),
which the function cannot check.</p>

<p><strong>5. The full analysis of Modelica_LinearSystems2.</strong> Call
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Analysis.FullAnalysis\">Analysis.FullAnalysis</a> (Call
Function..., or <code>OpenIPSL.Examples.LinearizationWithDelays.Analysis.FullAnalysis();</code>). It writes an HTML report
in the working directory: each eigenvalue with its time constant or frequency and damping, whether it is controllable and
observable, the states it involves most, the invariant zeros, and plots of the poles and zeros and of the step and
frequency responses. It calls the analysis of Modelica_LinearSystems2 without the states whose rows of <code>A</code> and
<code>B</code> are zero: <code>Modelica_LinearSystems2.ModelAnalysis.FullAnalysis</code> called directly on
<code>PlantPadeDelay</code> stops with &quot;Failed to expand 0.0/0.0&quot; on the three states of the infinite bus
(<a href=\"https://github.com/modelica/Modelica_LinearSystems2/issues/275\">Modelica_LinearSystems2 issue #275</a>). Call
either one on a model that Dymola can translate and linearize: <code>BaseClasses.PartialPlant</code> is partial, and
<code>PlantFixedDelay</code> has the fixed delay. The report's <em>freq.</em> is <code>|&lambda;|/(2&pi;)</code>, 0.989 Hz
for the electromechanical mode, whose damped frequency is 0.981 Hz.</p>

<p><strong>6. Regenerate the record</strong> after changing the plant (its data, the operating point, <code>Teng</code>): replace
the values of <code>A</code>, <code>B</code>, <code>C</code>, <code>D</code> and the names in
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Data.PlantPadeDelayLinear\">Data.PlantPadeDelayLinear</a> with
those of the new <code>dslin.mat</code> (<code>DataFiles.readMATmatrix</code> reads <code>ABCD</code>; <code>xuyName</code>
holds the names), or write a new record that extends
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Data.LinearModel\">Data.LinearModel</a> and redeclare
<code>linearData</code> of <code>LinearVsNonlinear</code> with it.</p>

<p><strong>7. The deadband study.</strong> Call
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Analysis.DeadbandStudy\">Analysis.DeadbandStudy</a> with Call
Function..., or type in the command window</p>
<blockquote><pre>
OpenIPSL.Examples.LinearizationWithDelays.Analysis.DeadbandStudy();
</pre></blockquote>
<p>
It linearizes the plant without and with a deadband of 0.0006 pu and prints the modes of both, then
simulates
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinearDeadband\">LinearVsNonlinearDeadband</a> for the
four load steps, prints the table of the section on the deadband of the
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme\">Readme</a>, and plots SPEED and PMECH for each
step. Its inputs are the load steps, the deadband and the stop time. For one load step without the function, simulate
<code>LinearVsNonlinearDeadband</code> with the value of <code>dPstep</code> wanted and read <code>largestSpeed</code>,
<code>errorDeadband</code>, <code>errorNoDeadband</code> and <code>ratioPMECH</code> at the end of the simulation.</p>
</html>"));
  end Dymola;

  class OpenModelica "OpenModelica"
    extends Modelica.Icons.Information;
    annotation (DocumentationClass=true, Documentation(info="<html>
<h4>The application case in OpenModelica</h4>
<p>
Tested with OpenModelica 1.27.1 and 1.28.0. Every <code>simulate</code> of the two files names its solver,
<code>method=&quot;ida&quot;</code>: OpenModelica 1.28.0 takes CVODE when none is given, which at the tolerance of 1e-6 gives the
deadband table below only to one digit. Two files in the folder <code>Resources/scripts/LinearizationWithDelays/OpenModelica</code>
of the library carry the same steps:
</p>
<ul>
<li><code>LinearizationWithDelays.onb</code>, an OMNotebook with one cell per step: open it in OMNotebook, set the two paths of
the first cell (the <code>package.mo</code> of OpenIPSL and a work folder) and evaluate the cells in order (Shift+Enter);</li>
<li><code>LinearizationWithDelays.mos</code>, a script that runs them all: in OMShell or an OMNotebook cell, load OpenIPSL with
<code>loadFile</code>, change to a work folder with <code>cd</code>, and call <code>runScript</code> with the path of the
script.</li>
</ul>
<p>
On Windows, OpenModelica 1.27.1 passes the names of the variables of <code>plot</code> to OMPlot in single quotes,
so a <code>plot</code> run from OMShell or the script opens an error box, &quot;Following variable(s) are not found&quot;; the
results are written all the same. View them in the OMNotebook, which draws its plots itself, or open the result files in
the Plotting perspective of OMEdit.
</p>
<p>The steps:</p>
<ol>
<li><strong>Time simulation</strong> of
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.CompareDelayVariants\">CompareDelayVariants</a>
(<code>simulate</code>, then <code>plot</code>).</li>
<li><strong>The plant with the fixed delay.</strong> <code>linearize(OpenIPSL.Examples.LinearizationWithDelays.PlantFixedDelay,
stopTime=0)</code> returns a linear model with 20 states. <code>getErrorString()</code> gives only a warning about alias variables
with redundant start or conflicting nominal values, as it does for every model of this example, the plant with the Pade
approximation included; no message says that the delay was left out. Its state matrix has an eigenvalue at
+5.714 1/s, which the plant does not have, and its electromechanical pair (1.039 Hz, damping ratio 0.111) is that of
neither the Pade model (0.981 Hz) nor the plant without a transport lag (1.075 Hz): it is the pair of the machine without
the governor's response to the speed, because the delayed signal does not vary in the linear model. A fixed delay has no
finite-dimensional state-space form, and OpenModelica returns one without the delay and without saying so.</li>
<li><strong>The plant with the Pade approximation.</strong> <code>linearize</code> writes <code>linearized_model.mo</code>,
whose parameters <code>A</code>, <code>B</code>, <code>C</code> and <code>D</code> the script reads with
<code>getParameterValue</code> and puts into a record that extends
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Data.LinearModel\">Data.LinearModel</a> (with
<code>loadString</code>). <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.modes\">Functions.modes</a>
returns the eigenvalues with their frequency and damping ratio: the same as in Dymola.</li>
<li><strong>Linear against nonlinear.</strong> A model that extends
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinear\">LinearVsNonlinear</a> and redeclares
<code>linearData</code> with that record is simulated and plotted.</li>
<li><strong>The deadband study.</strong> The plant with a deadband of 0.0006 pu (<code>OMPlantDeadband</code>) is linearized. The
model <code>OMDeadband</code>, which extends
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinearDeadband\">LinearVsNonlinearDeadband</a> with
the two linear models obtained, is simulated for four load steps, and after each the script returns one row of the table of the
section on the deadband of the <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme\">Readme</a>.</li>
</ol>
<p>Two points that differ from Dymola:</p>
<ul>
<li>OpenModelica orders the outputs of a linear model by name: <code>y[1]</code> is <code>PELEC</code>, then
<code>PMECH</code>, <code>SPEED</code> (see <code>y_PELEC = y[1]</code> in <code>linearized_model.mo</code>). The record
written by the script lists its <code>yNames</code> in that order, and <code>LinearVsNonlinear</code> picks the outputs by
name (<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.indexOf\">Functions.indexOf</a>).</li>
<li>In a script run with <code>omc</code>, <code>Modelica.Utilities.Streams.print</code> shows nothing; this is why the package has
<code>Functions.modes</code>, which returns a table, besides <code>Functions.printModes</code>.</li>
</ul>
<p>The script is also a template: <code>--linearizationDumpLanguage=modelica</code> makes <code>linearize</code> write a
Modelica model, and <code>python</code> in place of <code>modelica</code> writes the matrices for Python.</p>
</html>"));
  end OpenModelica;

  class SystemModeler "Wolfram System Modeler"
    extends Modelica.Icons.Information;
    annotation (DocumentationClass=true, Documentation(info="<html>
<h4>The application case in Wolfram System Modeler</h4>
<p>
Tested with System Modeler 15.0 and its Wolfram Language functions (<code>SystemModelSimulate</code>,
<code>SystemModelLinearize</code>). Two files in the folder <code>Resources/scripts/LinearizationWithDelays/SystemModeler</code>
of the library carry the same steps; each takes about 7 minutes:</p>
<ul>
<li><code>LinearizationWithDelays.nb</code>, a Mathematica notebook with one section per step: open it, set the two paths of its
first input cell (the <code>package.mo</code> of OpenIPSL and a work folder) and choose Evaluation &gt; Evaluate Notebook;</li>
<li><code>LinearizationWithDelays.wls</code>, a script that runs them all from a command prompt:</li>
</ul>
<blockquote><pre>
wolframscript -file LinearizationWithDelays.wls C:/path/to/OpenIPSL/package.mo C:/path/to/a/work/folder
</pre></blockquote>
<p>Both write the figures as PNG files to the work folder. The time simulations of step 1 run in the Simulation Center as well.</p>
<ol>
<li><strong>Time simulation</strong> of
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.CompareDelayVariants\">CompareDelayVariants</a>.</li>
<li><strong>The operating point.</strong> Each plant is linearized at its initial values, which the script reads from a
simulation of 1 s and passes to <code>SystemModelLinearize</code>.</li>
<li><strong>The plant with the fixed delay.</strong> The numeric method (<code>Method -&gt; &quot;NumericDerivative&quot;</code>)
returns a linear model with 20 states and the same electromechanical pair as OpenModelica (1.039 Hz, damping ratio 0.111),
without a warning: the delay, which has no finite-dimensional state-space form, is left out. The symbolic method (<code>&quot;SymbolicDerivative&quot;</code>) fails,
for the plant with the Pade approximation as well.</li>
<li><strong>The plant with the Pade approximation</strong>, numeric method: 22 states, and matrices that differ from those of
Dymola by at most 2.3e-6 (A, except the entries of the lag of the acceleration limiter, up to 1e5 in size, which differ by at most 5e-9 of their value), 5.2e-7 (B), 1.3e-7 (C and D). System Modeler orders the outputs by name, as OpenModelica does.</li>
<li><strong>Linear against nonlinear.</strong> The script writes the linear model as a record that extends
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Data.LinearModel\">Data.LinearModel</a> into a model that extends
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinear\">LinearVsNonlinear</a>
(<code>WSMLinearVsNonlinear.mo</code> in the work folder), simulates it, plots it, and prints the largest differences.</li>
<li><strong>The deadband study.</strong> The plant with a deadband of 0.0006 pu is linearized; its steady state is in the middle
of the deadband. The model
<code>WSMDeadband</code>, which extends
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinearDeadband\">LinearVsNonlinearDeadband</a> with
the two linear models obtained, is simulated for four load steps, and the script prints the table of the section on the deadband
of the <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme\">Readme</a>.</li>
</ol>
</html>"));
  end SystemModeler;
  annotation (DocumentationClass=true, Documentation(info="<html>
<h4>Linearization of models with time delays</h4>
<p>
A linear model of a power system is the basis of small-signal stability analysis and of control design. A Modelica tool
obtains it by differentiating the equations of the model at an operating point. A time delay <code>y(t) = u(t - T)</code>,
the Modelica operator <code>delay</code>, cannot be treated this way: its transfer function <code>e<sup>-sT</sup></code> is
not a ratio of polynomials, and no finite set of states represents it. A Pade approximation replaces it with a rational
transfer function of the same gain at all frequencies; the second order one used here,
<a href=\"modelica://Modelica.Blocks.Nonlinear.PadeDelay\">Modelica.Blocks.Nonlinear.PadeDelay</a> with <code>n = m = 2</code>,
adds two states, and its zeros in the right half plane make it respond to a step before the delay has elapsed, while the
true delay holds its output.
</p>
<p>
This application case (OpenIPSL issue #292) uses the turbine governor
<a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.TG.GGOV1\">GGOV1</a>, whose transport lag <code>Teng</code> is either a
fixed delay or its Pade approximation (parameter <code>delay</code>), on a machine connected to an infinite bus
(<a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIB\">Tests.BaseClasses.SMIB</a>, with the data of
<a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1\">Tests.Controls.PSSE.TG.GGOV1</a> and <code>Teng = 0.5</code> s).
It shows four things:
</p>
<ol>
<li>how to compare the two variants in time simulation:
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.CompareDelayVariants\">CompareDelayVariants</a>;</li>
<li>what the tools do with a delay, which has no finite-dimensional state-space form, and how to linearize the plant with its
approximation:
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantFixedDelay\">PlantFixedDelay</a> and
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\">PlantPadeDelay</a>, with the instructions of each
tool below;</li>
<li>how to compare the linear model with the nonlinear ones:
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinear\">LinearVsNonlinear</a>, which uses a record
(<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Data.LinearModel\">Data.LinearModel</a>) and so runs in every
tool;</li>
<li>what a linear model says, and does not say, about a plant whose governor has a deadband:
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinearDeadband\">LinearVsNonlinearDeadband</a> and
the section on the deadband below.</li>
</ol>
<p>Instructions for each tool:</p>
<ul>
<li><a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme.Dymola\">Dymola</a>: the GUI, the scripting
commands, a function that linearizes and compares in one call, and the full analysis report of Modelica_LinearSystems2;</li>
<li><a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme.OpenModelica\">OpenModelica</a>: an OMNotebook and a
script;</li>
<li><a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme.SystemModeler\">Wolfram System Modeler</a>: a
Wolfram Language script.</li>
</ul>

<h4>Results</h4>
<p>The plant linearized with each tool:</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Tool</th><th>Fixed delay</th><th>Pade approximation</th></tr>
<tr><td>Dymola 2026x Refresh 1</td><td>refused, with a message</td><td>22 states; 0.981 Hz, damping ratio 0.128</td></tr>
<tr><td>OpenModelica 1.27.1</td><td>20 states, no message about the delay; an unstable eigenvalue at +5.714 1/s that the plant does not have</td>
<td>the same eigenvalues</td></tr>
<tr><td>System Modeler 15.0</td><td>numeric method: 20 states, no message about the delay</td>
<td>numeric method: the same matrices</td></tr>
</table>
<p>
For comparison, the plant without a transport lag (<code>Teng = 0</code>, 20 states) has its electromechanical mode at
1.075 Hz with a damping ratio of 0.091 (Dymola). After a load step of 0.01 pu, the largest differences over 20 s are (the
three tools agree on the swing to two significant digits; the other columns give their range, and at a tolerance of 1e-8
Dymola's Pade minus fixed is 4.6e-5 in PMECH and 9.9e-5 in PELEC):
</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Output</th><th>Swing of the fixed-delay plant (pu)</th><th>Pade minus fixed (pu)</th><th>Linear minus Pade (pu)</th></tr>
<tr><td>SPEED</td><td>9.6e-5</td><td>1.9e-6</td><td>1.0e-8 to 1.1e-8</td></tr>
<tr><td>PMECH</td><td>3.9e-4</td><td>4.6e-5 to 4.9e-5</td><td>6.6e-8 to 8.9e-8</td></tr>
<tr><td>PELEC</td><td>6.7e-3</td><td>9.8e-5 to 1.0e-4</td><td>8.3e-7 to 8.6e-7</td></tr>
</table>
<p>
The linear model reproduces the plant it was obtained from, and the Pade approximation is close to the fixed delay. PMECH
differs most 0.74 s after the step: the approximation responds from the step on, the delay 0.5 s later, and the largest
difference comes after both have started to respond (Dymola and OpenModelica); SPEED and PELEC differ most about a second
later (Dymola). How the linear model departs from the plant for larger steps is shown in
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinear\">LinearVsNonlinear</a>.
</p>

<h4>The deadband of the governor</h4>
<p>
When <code>db</code> is not zero, GGOV1 passes the speed error through a deadband
(<a href=\"modelica://Modelica.Blocks.Nonlinear.DeadZone\">DeadZone</a>) between <code>-db</code> and <code>+db</code>, so
<code>db</code> is half its width: its output is <code>sign(e)*max(abs(e) - db, 0)</code> for a speed error <code>e</code>,
zero while <code>abs(e)</code> is smaller than <code>db</code>. Unlike the delay it has a slope, but the
slope depends on where the operating point lies. In steady state the speed error is zero:
</p>
<ul>
<li><code>db = 0</code>, the plant above: the speed error goes straight through, with slope 1. (A <code>DeadZone</code> with
<code>db = 0</code> would have the operating point on its edge, where Dymola and OpenModelica take the slope as 1 and System Modeler as 0,
without a message.)</li>
<li><code>db &gt; 0</code>: the operating point lies in the middle of the deadband, where the slope is 0. A linear model without
the governor's response to the speed is now the right one, for disturbances that keep the speed within the deadband.</li>
</ul>
<p>
With <code>db = 0.0006</code> pu the three tools return the same linear model, with the electromechanical mode at 1.039 Hz and a
damping ratio of 0.111 in place of 0.981 Hz and 0.128. This pair would be wrong for <code>db = 0</code>. The table
compares the nonlinear plant with this deadband (Pade approximation) with two linear models, that of the same plant and that of
the plant with <code>db = 0</code>, for load steps of increasing size (the three tools give the same values):
</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th><code>dPstep</code> (pu)</th><th>0.1</th><th>0.3</th><th>0.5</th><th>1.0</th></tr>
<tr><td>Largest speed deviation (pu)</td><td>0.00056</td><td>0.0017</td><td>0.0028</td><td>0.0057</td></tr>
<tr><td>Largest SPEED difference / swing, linear model with <code>db = 0.0006</code></td><td>0.1 %</td><td>4.6 %</td>
<td>7.7 %</td><td>16 %</td></tr>
<tr><td>Largest SPEED difference / swing, linear model with <code>db = 0</code></td><td>8.8 %</td><td>5.5 %</td><td>2.8 %</td>
<td>8.5 %</td></tr>
<tr><td>Swing of PMECH / swing given by the linear model with <code>db = 0</code></td><td>0</td><td>0.52</td><td>0.69</td>
<td>0.90</td></tr>
</table>
<p>
To obtain this table, call
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Analysis.DeadbandStudy\">Analysis.DeadbandStudy</a> in Dymola,
or run the script of OpenModelica or System Modeler (the last step of each). In any tool, one column is a simulation of
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinearDeadband\">LinearVsNonlinearDeadband</a> with
that <code>dPstep</code>: the four rows are the last values of <code>largestSpeed</code>, <code>errorDeadband</code>,
<code>errorNoDeadband</code> and <code>ratioPMECH</code>, the two errors as fractions of the SPEED swing, which the table
gives in percent (<code>100*errorDeadband</code>, <code>100*errorNoDeadband</code>).
</p>
<p>
The step of 0.1 pu stays within the deadband: PMECH does not move, and the linear model of the plant is right. Beyond the
deadband the governor acts on a part of each swing that grows with the disturbance, and neither linear model holds: the one with
the deadband gives a PMECH that never moves, the one without it gives too much. (At 1.0 pu the other nonlinearities of the plant
count as well: the linear model of the plant without a deadband is then 9 % off in PMECH, see
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinear\">LinearVsNonlinear</a>.) As the oscillation
decays the speed returns into the deadband, and the plant takes the mode of the linear model with the deadband: after the steps
of 0.3 and 0.5 pu the damping ratio of SPEED goes from 0.12 to 0.11 within a few swings. A linear model of a plant with a deadband is therefore stated with the size of the disturbance it is meant for, and the governor with and
without the deadband are two cases to study, not one.
</p>

<h4>Before trusting a linear model</h4>
<p>
The linear models of the fixed delay obtained with OpenModelica and System Modeler are wrong and were returned without a
message about the delay: they miss the governor's response to the speed. Three checks find such a model, and a fourth applies to one that is right:
</p>
<ul>
<li>Look for what cannot be differentiated: <code>delay</code>, and blocks at the edge of a switch, such as a deadband of
width zero or a limiter at its limit. Use a differentiable variant, or an operating point off the edge.</li>
<li>Compare the linear model with the nonlinear one in time simulation, for a small disturbance, as
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinear\">LinearVsNonlinear</a> does.</li>
<li>Compare the eigenvalues given by two tools, and look for unstable ones that the time simulation does not show.</li>
<li>Ask up to which disturbance the model holds: repeat the comparison in time simulation with a disturbance of the size of
interest, above all when the operating point lies inside a deadband.</li>
</ul>

<h4>Reference</h4>
<p>
L. Vanfretti and C. R. Laughman, &quot;Power System Modeling for Identification and Control Applications using Modelica and
OpenIPSL&quot;, 2024 IEEE Conference on Control Technology and Applications (CCTA), pre-print
<a href=\"https://doi.org/10.13140/RG.2.2.17471.11680\">doi:10.13140/RG.2.2.17471.11680</a>: linearization of OpenIPSL models
in Dymola for identification and control.
</p>
</html>"));
end Readme;
