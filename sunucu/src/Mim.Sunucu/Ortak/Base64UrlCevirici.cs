using System.Buffers.Text;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Mim.Sunucu.Ortak;

/// <summary>İkili veri JSON’da base64url yazılır, dolgusuz.</summary>
internal sealed class Base64UrlCevirici : JsonConverter<byte[]>
{
    public override byte[] Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
    {
        try
        {
            return Base64Url.DecodeFromChars(reader.GetString());
        }
        catch (Exception hata) when (hata is FormatException or InvalidOperationException)
        {
            throw new JsonException("base64url değil");
        }
    }

    public override void Write(Utf8JsonWriter writer, byte[] value, JsonSerializerOptions options) =>
        writer.WriteStringValue(Base64Url.EncodeToString(value));
}
