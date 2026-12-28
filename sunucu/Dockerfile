# syntax=docker/dockerfile:1
# Derleme bağlamı sunucu/ klasörüdür: docker build sunucu
FROM mcr.microsoft.com/dotnet/sdk:10.0@sha256:bef136a371963aaa46ec97882845ef6f54dec15728bb4b128b1c2a400ffbc9b4 AS derleme
WORKDIR /kaynak
# Önce yalnız proje dosyaları: kod değişince paketler önbellekten gelir.
COPY global.json Directory.Build.props Directory.Packages.props .editorconfig ./
COPY src/Mim.Sunucu/Mim.Sunucu.csproj src/Mim.Sunucu/packages.lock.json src/Mim.Sunucu/
RUN dotnet restore src/Mim.Sunucu --locked-mode
COPY src/ src/
RUN dotnet publish src/Mim.Sunucu -c Release --no-restore -o /uygulama /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0@sha256:482bca7e7729e4a3231f67968b91a9ae167943e8d9f1c9b3e8f4ec0216c3afeb
WORKDIR /uygulama
ENV ASPNETCORE_HTTP_PORTS=8080 DOTNET_NOLOGO=1
COPY --from=derleme /uygulama ./
USER $APP_UID
EXPOSE 8080
# İmajda curl yok; bash'in kendi ağ bağlantısı yeter.
HEALTHCHECK --interval=10s --timeout=5s --start-period=30s --retries=6 \
  CMD ["bash", "-c", "exec 3<>/dev/tcp/127.0.0.1/8080 && printf 'GET /saglik HTTP/1.0\\r\\nHost: localhost\\r\\n\\r\\n' >&3 && head -n 1 <&3 | grep -q ' 200 '"]
ENTRYPOINT ["dotnet", "Mim.Sunucu.dll"]
