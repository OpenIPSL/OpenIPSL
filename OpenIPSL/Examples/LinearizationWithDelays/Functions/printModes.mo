within OpenIPSL.Examples.LinearizationWithDelays.Functions;
function printModes "Print the eigenvalues of a state matrix with their frequency and damping ratio"
  extends Modelica.Icons.Function;
  input Real A[:, size(A, 1)] "State matrix";
  input Real zeroTol=1e-9 "Eigenvalues with a smaller magnitude are counted as zero";
  output Real eigenValues[size(A, 1), 2] "Eigenvalues (real part, imaginary part)";
  output Integer nZero "Number of eigenvalues counted as zero";
protected
  Real mag "Magnitude of an eigenvalue";
  constant Real twoPi=2*Modelica.Constants.pi "Radians per cycle (full path: OpenModelica does not resolve the library's import C when the function is called from a script)";
algorithm
  eigenValues := Modelica.Math.Matrices.eigenValues(A);
  nZero := 0;
  Modelica.Utilities.Streams.print(" Real part (1/s)  Imag. part (rad/s)  Frequency (Hz)  Damping ratio");
  for i in 1:size(A, 1) loop
    mag := sqrt(eigenValues[i, 1]^2 + eigenValues[i, 2]^2);
    if mag < zeroTol then
      nZero := nZero + 1;
    else
      Modelica.Utilities.Streams.print(String(eigenValues[i, 1], significantDigits=8, minimumLength=16, leftJustified=false)
        + String(eigenValues[i, 2], significantDigits=8, minimumLength=19, leftJustified=false)
        + String(abs(eigenValues[i, 2])/twoPi, significantDigits=5, minimumLength=16, leftJustified=false)
        + String(-eigenValues[i, 1]/mag, significantDigits=5, minimumLength=15, leftJustified=false));
    end if;
  end for;
  Modelica.Utilities.Streams.print("  and " + String(nZero) + " eigenvalue(s) of magnitude below " + String(zeroTol));
  annotation (Documentation(info="<html>
<p>
Computes the eigenvalues of the state matrix <code>A</code> with
<a href=\"modelica://Modelica.Math.Matrices.eigenValues\">Modelica.Math.Matrices.eigenValues</a> and prints, for each
eigenvalue <code>&lambda; = &sigma; + j&omega;</code> that is not zero, its frequency <code>|&omega;|/(2&pi;)</code> and
damping ratio <code>-&sigma;/|&lambda;|</code>. It uses only the Modelica Standard Library and runs in every tool, for
example on the stored linear model:
</p>
<blockquote><pre>
OpenIPSL.Examples.LinearizationWithDelays.Functions.printModes(
  OpenIPSL.Examples.LinearizationWithDelays.Data.PlantPadeDelayLinear().A);
</pre></blockquote>
</html>"));
end printModes;
