controladdin "GDrive Surf Visor Ampliado"
{
    Scripts = 'JavaScript/gdriveVisorAmpliado.js';
    StartupScript = 'JavaScript/gdriveVisorAmpliadoStartup.js';
    MinimumHeight = 480;
    RequestedHeight = 720;
    MinimumWidth = 1;
    MaximumHeight = 2260;
    HorizontalStretch = true;
    VerticalStretch = true;
    VerticalShrink = true;
    HorizontalShrink = true;

    event ControlAddinReady();
    event OnSurfError(ErrorText: Text);

    procedure LoadEmbed(Url: Text)
    procedure LoadDocument(FileName: Text; Extension: Text; ContentBase64: Text)
    procedure SetBaseUrl(Url: Text)
    procedure SetVisible(IsVisible: Boolean)
}
