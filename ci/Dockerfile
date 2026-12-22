ARG BASE_IMAGE
FROM ${BASE_IMAGE}
WORKDIR C:/suite
RUN mkdir C:\results && icacls C:\results /grant "*S-1-5-32-545:(OI)(CI)M"
COPY .github/workflows/windows.yml .
COPY ci/test.ps1 .
USER ContainerUser
CMD ["powershell.exe", "-NoProfile", "-NonInteractive", "-File", "C:\\suite\\test.ps1"]
