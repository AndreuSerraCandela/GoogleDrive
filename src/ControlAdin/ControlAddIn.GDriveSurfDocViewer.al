controladdin "GDrive Surf Doc Viewer"
{
    Scripts = 'JavaScript/gdriveSurfDocViewer.js';
    StartupScript = 'JavaScript/gdriveSurfDocViewerStartup.js';
    MinimumHeight = 280;
    RequestedHeight = 420;
    MinimumWidth = 1;
    MaximumHeight = 2260;
    HorizontalStretch = true;
    VerticalStretch = true;
    VerticalShrink = true;
    HorizontalShrink = true;

    event ControlAddinReady();
    event onView();
    event OnSiguiente();
    event OnAnterior();
    event OnDownload();
    event FileUploaded(filesJson: Text);
    event FileSelected(filesJson: Text);
    event OnSurfError(ErrorText: Text);

    procedure LoadEmbed(Url: Text)
    procedure LoadDocument(FileName: Text; Extension: Text; ContentBase64: Text)
    procedure SetBaseUrl(Url: Text)
    procedure SetVisible(IsVisible: Boolean)
}
