within OpenIPSL.Examples.LinearizationWithDelays.Analysis;
function DeadbandStudy "Dymola only: linearize the plant with and without a governor deadband, and print how far each linear model holds"
  extends Modelica.Icons.Function;
  input Types.PerUnit dPsteps[:]={0.1, 0.3, 0.5, 1.0} "Load steps to simulate (pu, system base)";
  input Types.PerUnit db=0.0006 "Deadband of the governor (greater than 0)";
  input Types.Time stopTime=20 "Stop time of each simulation";
protected
  constant String pkg="OpenIPSL.Examples.LinearizationWithDelays." "Path of the package";
  String modelName=pkg + "LinearVsNonlinearDeadband(db=" + String(db) + ")" "Model to simulate";
  Modelica_LinearSystems2.StateSpace ssNoDeadband=Modelica_LinearSystems2.ModelAnalysis.Linearize(pkg + "PlantPadeDelay")
    "Linear model of the plant without a deadband";
  Modelica_LinearSystems2.StateSpace ssDeadband=Modelica_LinearSystems2.ModelAnalysis.Linearize(
    pkg + "PlantPadeDelay(gGOV1(db=" + String(db) + "))") "Linear model of the plant with the deadband";
  Data.PlantPadeDelayLinear storedNoDeadband "The stored linear model without the deadband";
  Data.PlantDeadbandLinear storedDeadband "The stored linear model with the deadband";
  Boolean ok "True if the simulation succeeded";
  String file "Name of a result file";
  Integer n "Number of points of the result file";
  Real row[:, :] "Trajectories of the four variables of the table; their last values make a row";
  Real ev[:, 2] "Eigenvalues, assigned so that the command line does not echo them";
  Integer nZero "Number of zero eigenvalues, assigned for the same reason";
  Boolean removed "Result of removePlots, assigned so that the command line does not echo it";
  Integer window "Plot window of createPlot, assigned for the same reason";
algorithm
  assert(db > 0, "The deadband db must be greater than 0.");
  Modelica.Utilities.Streams.print("1. The plant without a deadband (db = 0)");
  (ev, nZero) := Functions.printModes(ssNoDeadband.A);
  Modelica.Utilities.Streams.print("Largest difference from the A matrix of the stored record: "
    + String(max(abs(ssNoDeadband.A - storedNoDeadband.A)), significantDigits=3));
  Modelica.Utilities.Streams.print("2. The plant with a deadband of " + String(db) + " pu");
  (ev, nZero) := Functions.printModes(ssDeadband.A);
  Modelica.Utilities.Streams.print("Largest difference from the A matrix of the stored record: "
    + String(max(abs(ssDeadband.A - storedDeadband.A)), significantDigits=3));
  Modelica.Utilities.Streams.print("3. The nonlinear plant with the deadband against the two linear models");
  Modelica.Utilities.Streams.print(" dPstep (pu)  Largest speed    SPEED error, linear  SPEED error, linear  PMECH swing / linear");
  Modelica.Utilities.Streams.print("              deviation (pu)   with deadband (%)    without (%)          without deadband");
  removed := removePlots(true);
  for i in 1:size(dPsteps, 1) loop
    file := "DeadbandStudy_" + String(i);
    ok := simulateExtendedModel(modelName, stopTime=stopTime, numberOfIntervals=20000, method="Dassl", tolerance=1e-6,
      resultFile=file, initialNames={"dPstep"}, initialValues={dPsteps[i]});
    if ok then
      n := readTrajectorySize(file + ".mat");
      row := readTrajectory(file + ".mat", {"largestSpeed", "errorDeadband", "errorNoDeadband", "ratioPMECH"}, n);
      Modelica.Utilities.Streams.print(String(dPsteps[i], significantDigits=3, minimumLength=12, leftJustified=false)
        + String(row[1, n], significantDigits=3, minimumLength=16, leftJustified=false)
        + String(100*row[2, n], significantDigits=3, minimumLength=21, leftJustified=false)
        + String(100*row[3, n], significantDigits=3, minimumLength=21, leftJustified=false)
        + String(row[4, n], significantDigits=3, minimumLength=22, leftJustified=false));
      window := createPlot(id=i, position={20 + 40*i, 20 + 40*i, 700, 600}, heading="Load step of " + String(dPsteps[i]) + " pu",
        y={"yNonlinear[1]", "yDeadband.y[1]", "yNoDeadband.y[1]"}, grid=true, subPlot=101, filename=file + ".mat",
        colors={{0,0,0}, {28,108,200}, {238,46,47}}, patterns={LinePattern.Solid, LinePattern.Dash, LinePattern.Dash});
      window := createPlot(id=i, y={"yNonlinear[2]", "yDeadband.y[2]", "yNoDeadband.y[2]"}, grid=true, subPlot=102,
        filename=file + ".mat", colors={{0,0,0}, {28,108,200}, {238,46,47}},
        patterns={LinePattern.Solid, LinePattern.Dash, LinePattern.Dash});
    else
      Modelica.Utilities.Streams.print("The simulation with dPstep = " + String(dPsteps[i]) + " failed: see the simulation log.");
    end if;
  end for;
  annotation (__Dymola_interactive=true, Documentation(info="<html>
<p>
<strong>Dymola only</strong>: this function uses the library
<a href=\"modelica://Modelica_LinearSystems2\">Modelica_LinearSystems2</a> and Dymola's built-in commands
<code>simulateExtendedModel</code>, <code>readTrajectory</code> and <code>createPlot</code>, which are shipped with Dymola. The scripts of the other tools
print the same table (see the <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme\">Readme</a>).
</p>
<p>It reproduces the deadband study of the Readme:</p>
<ol>
<li>linearizes <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\">PlantPadeDelay</a> with
<code>db = 0</code>, prints its modes
(<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.printModes\">printModes</a>) and the largest
difference from the stored record;</li>
<li>does the same with the deadband <code>db</code>;</li>
<li>simulates
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinearDeadband\">LinearVsNonlinearDeadband</a>, which
uses the stored records, for each load step of <code>dPsteps</code>, and prints one line of the table for each;</li>
<li>plots the deviations of SPEED (top) and PMECH (bottom), one window per load step: the nonlinear plant (black), the linear
model with the deadband (blue, dashed) and the one without it (red, dashed).</li>
</ol>
<p>
To run it, right-click on the function in the package browser, select <em>Call Function...</em> and click <em>OK</em>,
or type in the command line:
</p>
<blockquote><pre>
OpenIPSL.Examples.LinearizationWithDelays.Analysis.DeadbandStudy();
</pre></blockquote>
<p>
The result files <code>DeadbandStudy_1.mat</code> and so on are written in the working directory.
</p>
</html>"));
end DeadbandStudy;
