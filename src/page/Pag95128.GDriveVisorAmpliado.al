page 95128 "GDrive Visor Ampliado"
{
    PageType = Card;
    Caption = 'Expanded Viewer';
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            usercontrol(Visor; "GDrive Surf Visor Ampliado")
            {
                ApplicationArea = All;

                trigger ControlAddinReady()
                begin
                    IsReady := true;
                    ShowData();
                end;

                trigger OnSurfError(ErrorText: Text)
                begin
                    Message(CouldNotOpenExpandedLbl, ErrorText);
                end;
            }
        }
    }

    var
        IsReady: Boolean;
        ContentUrl: Text;
        CouldNotOpenExpandedLbl: Label 'The expanded viewer could not be opened. %1';

    trigger OnOpenPage()
    begin
        ShowData();
    end;

    procedure LoadPdfViaUrl(Url: Text)
    begin
        ContentUrl := Url;
        ShowData();
    end;

    procedure LoadPdfFromBlob(Base64Data: Text)
    begin
        // Ampliado Surf espera URL de sesión; Base64 se convierte en AL antes de abrir.
        ContentUrl := '';
    end;

    procedure LoadPdfFromBlobNamed(Base64Data: Text; FileName: Text; Extension: Text)
    begin
        ContentUrl := '';
    end;

    local procedure ShowData()
    begin
        if not IsReady then
            exit;
        if ContentUrl = '' then
            exit;
        CurrPage.Visor.LoadEmbed(ContentUrl);
    end;
}
