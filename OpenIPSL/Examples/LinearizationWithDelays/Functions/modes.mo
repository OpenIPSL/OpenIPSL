within OpenIPSL.Examples.LinearizationWithDelays.Functions;
function modes "Eigenvalues of a state matrix with their frequency and damping ratio, as a table"
  extends Modelica.Icons.Function;
  input Real A[:, size(A, 1)] "State matrix";
  output Real table[size(A, 1), 4] "One row per eigenvalue: real part (1/s), imaginary part (rad/s), frequency (Hz), damping ratio";
protected
  Real ev[size(A, 1), 2] "Eigenvalues";
  Real mag "Magnitude of an eigenvalue";
  constant Real twoPi=2*Modelica.Constants.pi "Radians per cycle (full path: OpenModelica does not resolve the library's import C when the function is called from a script)";
algorithm
  ev := Modelica.Math.Matrices.eigenValues(A);
  for i in 1:size(A, 1) loop
    mag := sqrt(ev[i, 1]^2 + ev[i, 2]^2);
    table[i, :] := {ev[i, 1], ev[i, 2], abs(ev[i, 2])/twoPi, if mag > 0 then -ev[i, 1]/mag else 0};
  end for;
  annotation (Documentation(info="<html>
<p>
Returns, for each eigenvalue <code>&lambda; = &sigma; + j&omega;</code> of the state matrix <code>A</code>
(<a href=\"modelica://Modelica.Math.Matrices.eigenValues\">Modelica.Math.Matrices.eigenValues</a>), a row with
<code>&sigma;</code>, <code>&omega;</code>, the frequency <code>|&omega;|/(2&pi;)</code> and the damping ratio
<code>-&sigma;/|&lambda;|</code> (zero for a zero eigenvalue). It uses only the Modelica Standard Library and runs in
every tool; a scripting environment shows the returned table, while
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.printModes\">printModes</a> prints it.
</p>
</html>"));
end modes;
