page 95143 "Pdf Viewer"
{
    PageType = Card;
    Caption = 'Pdf Viewer';
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            usercontrol(PDFViewer1; "PDFV PDF Viewer")
            {
                ApplicationArea = All;

                trigger ControlAddinReady()
                var
                    Language: Text;
                    WindowsLanguage: Record "Windows Language";
                    IdLanguage: Integer;
                begin
                    IdLanguage := GlobalLanguage;
                    if WindowsLanguage.Get(IdLanguage) then
                        IdLanguage := WindowsLanguage."Primary Language ID";
                    case IdLanguage of
                        1034:
                            Language := 'es-ES';
                        else
                            Language := 'en-US';
                    end;
                    CurrPage.PDFViewer1.InitializeControl('controlAddIn', Language);
                    IsReady := true;
                    ShowData();
                end;

                trigger onView()
                begin
                    // Ya estamos en página ampliada
                end;
            }
        }
    }

    var
        IsReady: Boolean;
        Content: Text;

    trigger OnOpenPage()
    begin
        ShowData();
    end;

    local procedure ShowData()
    begin
        if not IsReady then
            exit;
        if Content = '' then
            exit;

        CurrPage.PDFViewer1.SetVisible(true);
        // false = escala de página completa (el factbox usa true / 0.6)
        CurrPage.PDFViewer1.LoadPDF(Content, false);
    end;

    procedure LoadPdfViaUrl(Url: Text)
    begin
        Content := '';
    end;

    procedure LoadPdfFromBlob(Base64Data: Text)
    var
        ViewerClient: Codeunit "Doc. Attachment Mgmt. GDrive";
    begin
        Content := ViewerClient.SanitizeContentBase64(Base64Data);
        ShowData();
    end;
}
