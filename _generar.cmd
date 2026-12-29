del C:\Proyectos\ZX2SB\EXE\ZX2SB.exe
dotnet publish -c Release -r win-x64 -o C:\Proyectos\ZX2SB\EXE
del C:\Proyectos\ZX2SB\EXE\*.pdb
copy C:\Proyectos\ZX2SB\manual.txt C:\Proyectos\ZX2SB\EXE
pause "."