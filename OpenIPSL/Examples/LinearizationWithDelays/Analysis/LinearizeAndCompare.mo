within OpenIPSL.Examples.LinearizationWithDelays.Analysis;
function LinearizeAndCompare "Dymola only: linearize PlantPadeDelay, print its modes, and simulate the linear model against the nonlinear plants"
  extends Modelica.Icons.Function;
  input String plantModel="OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay" "Nonlinear plant to linearize";
  input String comparisonModel="OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinear" "Model that compares the linear and the nonlinear responses; its record linearData must list the outputs in the order of Data.PlantPadeDelayLinear";
  input Types.Time stopTime=20 "Stop time of the comparison";
  input Boolean useNewMatrices=true "Simulate the comparison with the matrices obtained now (true) or with the stored record (false)";
protected
  Boolean ok "True if the simulation succeeded";
  Modelica_LinearSystems2.StateSpace ss=Modelica_LinearSystems2.ModelAnalysis.Linearize(plantModel) "Linear model of the plant";
  Integer nx=size(ss.A, 1) "Number of states";
  Integer nu=size(ss.B, 2) "Number of inputs";
  Integer ny=size(ss.C, 1) "Number of outputs";
  Data.PlantPadeDelayLinear stored "The stored linear model";
  Integer nxStored=stored.nx "Number of states of the stored record";
  Integer row[stored.ny] "Row of ss.C and ss.D for each output of the stored record, found by name";
  String names[nx*nx + nx*nu + stored.ny*nx + stored.ny*nu] "Names of the matrix elements of the comparison model";
  Real values[nx*nx + nx*nu + stored.ny*nx + stored.ny*nu] "Values of the matrix elements";
  Real ev[nx, 2] "Eigenvalues";
  Integer nZero "Number of zero eigenvalues";
  Integer k "Index";
  Boolean removed "Result of removePlots, assigned so that the command line does not echo it";
  Integer window "Plot window of createPlot, assigned so that the command line does not echo it";
algorithm
  Modelica.Utilities.Streams.print("Linearized " + plantModel + ": " + String(nx) + " states, "
    + String(nu) + " input(s), " + String(ny) + " output(s).");
  (ev, nZero) := Functions.printModes(ss.A);
  if useNewMatrices and nx == nxStored and ny == stored.ny then
    for i in 1:stored.ny loop
      row[i] := Functions.indexOf(ss.yNames, stored.yNames[i]);
    end for;
    k := 0;
    for i in 1:nx loop
      for j in 1:nx loop
        k := k + 1;
        names[k] := "linearData.A[" + String(i) + "," + String(j) + "]";
        values[k] := ss.A[i, j];
      end for;
      for j in 1:nu loop
        k := k + 1;
        names[k] := "linearData.B[" + String(i) + "," + String(j) + "]";
        values[k] := ss.B[i, j];
      end for;
    end for;
    for i in 1:stored.ny loop
      for j in 1:nx loop
        k := k + 1;
        names[k] := "linearData.C[" + String(i) + "," + String(j) + "]";
        values[k] := ss.C[row[i], j];
      end for;
      for j in 1:nu loop
        k := k + 1;
        names[k] := "linearData.D[" + String(i) + "," + String(j) + "]";
        values[k] := ss.D[row[i], j];
      end for;
    end for;
    Modelica.Utilities.Streams.print("Simulating " + comparisonModel + " with the matrices obtained now.");
    ok := simulateExtendedModel(comparisonModel, stopTime=stopTime, numberOfIntervals=20000,
      method="Dassl", tolerance=1e-6, resultFile="LinearVsNonlinear", initialNames=names, initialValues=values);
  else
    if useNewMatrices then
      Modelica.Utilities.Streams.print("The plant now has " + String(nx) + " states and " + String(ny)
        + " outputs, the stored record " + String(nxStored) + " and " + String(stored.ny)
        + ": regenerate the record (see the Readme). Simulating with the stored record.");
    end if;
    ok := simulateModel(comparisonModel, stopTime=stopTime, numberOfIntervals=20000, method="Dassl",
      tolerance=1e-6, resultFile="LinearVsNonlinear");
  end if;
  if ok then
    removed := removePlots(true);
    window := createPlot(id=1, position={20, 20, 700, 800}, y={"plantFixedDelay.SPEED", "plantPadeDelay.SPEED", "yLinear[1].y"},
      grid=true, subPlot=101, filename="LinearVsNonlinear.mat", colors={{0,0,0}, {28,108,200}, {238,46,47}}, patterns={LinePattern.Solid, LinePattern.Solid, LinePattern.Dash});
    window := createPlot(id=1, y={"plantFixedDelay.PMECH", "plantPadeDelay.PMECH", "yLinear[2].y"},
      grid=true, subPlot=102, filename="LinearVsNonlinear.mat", colors={{0,0,0}, {28,108,200}, {238,46,47}}, patterns={LinePattern.Solid, LinePattern.Solid, LinePattern.Dash});
    window := createPlot(id=1, y={"plantFixedDelay.PELEC", "plantPadeDelay.PELEC", "yLinear[3].y"},
      grid=true, subPlot=103, filename="LinearVsNonlinear.mat", colors={{0,0,0}, {28,108,200}, {238,46,47}}, patterns={LinePattern.Solid, LinePattern.Solid, LinePattern.Dash});
    Modelica.Utilities.Streams.print("Done: the plot window shows the three responses.");
  else
    Modelica.Utilities.Streams.print("The simulation of " + comparisonModel + " failed: see the simulation log.");
  end if;
  annotation (__Dymola_interactive=true, Documentation(info="<html>
<p>
<strong>Dymola only</strong>: this function uses the library
<a href=\"modelica://Modelica_LinearSystems2\">Modelica_LinearSystems2</a> and Dymola's built-in commands
<code>simulateExtendedModel</code> and <code>createPlot</code>, which are shipped with Dymola. The other tools use the
scripts described in <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme\">Readme</a>.
</p>
<p>
The rows of <code>C</code> and <code>D</code> are passed to the comparison model by the names of the outputs
(<code>yNames</code> of the linear model and of the stored record), so the plant may declare its outputs in any order;
an output of the record that the plant does not have stops the function before the simulation. With
<code>useNewMatrices=false</code> the outputs are not looked up, and the stored record is simulated as it is.
</p>
<p>
The rows are written in the order of the outputs of the stored record
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Data.PlantPadeDelayLinear\">Data.PlantPadeDelayLinear</a>
(SPEED, PMECH, PELEC). A <code>comparisonModel</code> whose record <code>linearData</code> lists its outputs in another
order would receive them in the wrong rows, and the function cannot detect it: give such a model the outputs in the
order of the stored record.
</p>
<p>The function:</p>
<ol>
<li>linearizes <code>plantModel</code> (by default
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\">PlantPadeDelay</a>) at its initial
operating point with <code>Modelica_LinearSystems2.ModelAnalysis.Linearize</code>;</li>
<li>prints the eigenvalues of the state matrix with their frequencies and damping ratios
(<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.printModes\">printModes</a>);</li>
<li>simulates <code>comparisonModel</code> (by default
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinear\">LinearVsNonlinear</a>) with the
matrices just obtained in place of those of the stored record, so that a change of the plant's parameters is taken
into account without editing the record (as long as the number of states is unchanged);</li>
<li>plots the outputs of the fixed-delay plant (black), of the Pade plant (blue) and of the linear model (red, dashed).</li>
</ol>
<p>
To run it, right-click on the function in the package browser, select <em>Call Function...</em> and click <em>OK</em>,
or type in the command line:
</p>
<blockquote><pre>
OpenIPSL.Examples.LinearizationWithDelays.Analysis.LinearizeAndCompare();
</pre></blockquote>
<p>
Linearizing <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantFixedDelay\">PlantFixedDelay</a> with
this function fails: the fixed delay has no finite-dimensional state-space form.
</p>
</html>"));
end LinearizeAndCompare;
