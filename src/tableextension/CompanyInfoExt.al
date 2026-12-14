tableextension 95101 "Company Info Ext" extends "Company Information"
{
    fields
    {
        //añadir campo boolean llamado "Funcionalidad extendida"
        field(95135; "Funcionalidad extendida"; Boolean)
        {
            Caption = 'Extended Functionality';
            DataClassification = CustomerContent;
        }
        field(95100; "Expiracion Token GoogleDrive"; DateTime)
        {
            Caption = 'Google Drive Token Expiration';
            DataClassification = CustomerContent;
        }
        field(95101; "Url Api GoogleDrive"; Text[250])
        {
            Caption = 'Google Drive API URL';
            DataClassification = CustomerContent;
        }
        field(95102; "Token GoogleDrive"; Text[1024])
        {
            Caption = 'Google Drive Token';
            DataClassification = CustomerContent;
        }
        field(95103; "Refresh Token GoogleDrive"; Text[1024])
        {
            Caption = 'Google Drive Refresh Token';
            DataClassification = CustomerContent;
        }
        field(95104; "Google Client ID"; Text[250])
        {
            Caption = 'Google Client ID';
            DataClassification = CustomerContent;
        }
        field(95105; "Google Client Secret"; Text[250])
        {
            Caption = 'Google Client Secret';
            DataClassification = CustomerContent;
        }
        field(95106; "Google Project ID"; Text[250])
        {
            Caption = 'Google Project ID';
            DataClassification = CustomerContent;
        }
        field(95107; "Google Auth URI"; Text[250])
        {
            Caption = 'Google Auth URI';
            DataClassification = CustomerContent;
        }
        field(95108; "Google Token URI"; Text[250])
        {
            Caption = 'Google Token URI';
            DataClassification = CustomerContent;
        }
        field(95109; "Google Auth Provider Cert URL"; Text[250])
        {
            Caption = 'Google Auth Provider Cert URL';
            DataClassification = CustomerContent;
        }
        field(95110; "Root Folder"; Text[250])
        {

            Caption = 'Root Folder';
            DataClassification = CustomerContent;
            // trigger OnValidate()
            // var
            //     GoogleMapping: Record "Google Drive Folder Mapping";
            // begin
            //     If Rec."Root Folder" = '' Then begin
            //         If Confirm(DeleteRootFolderMsg, false) then
            //             "Root Folder ID" := ''
            //         else
            //             "Root Folder" := xRec."Root Folder";
            //         exit;
            //     end;

            //     If (xRec."Root Folder" <> "Root Folder") and
            //     ("Root Folder ID" <> '') and (xRec."Root Folder" <> '') then begin
            //         If Confirm(RenameRootFolderMsg, false) Then
            //             GoogleMapping.RenameFolder("Root Folder ID", "Root Folder");
            //     end;
            //     if "Root Folder" <> '' then
            //         "Root Folder ID" := GoogleMapping.RecuperarIdFolder("Root Folder", true, true);
            // end;
        }
        field(95111; "Root Folder ID"; Text[250])
        {
            Caption = 'Root Folder ID';
            DataClassification = CustomerContent;
        }
        field(95112; "Google Drive Manual"; Blob)
        {
            Caption = 'Google Drive Manual';
            DataClassification = CustomerContent;
        }
        field(95113; "Google Manual Last Update"; DateTime)
        {
            Caption = 'Google Drive Manual Last Update';
            DataClassification = CustomerContent;
        }

        // Campo para seleccionar el proveedor de almacenamiento
        field(95114; "Data Storage Provider"; Enum "Data Storage Provider")
        {
            Caption = 'Data Storage Provider';
            DataClassification = CustomerContent;
        }

        // Campos específicos para OneDrive
        field(95115; "OneDrive Client ID"; Text[250])
        {
            Caption = 'OneDrive Client ID';
            DataClassification = CustomerContent;
        }
        field(95116; "OneDrive Client Secret"; Text[250])
        {
            Caption = 'OneDrive Client Secret';
            DataClassification = CustomerContent;
        }
        field(95117; "OneDrive Tenant ID"; Text[250])
        {
            Caption = 'OneDrive Tenant ID';
            DataClassification = CustomerContent;
        }
        field(95118; "OneDrive Access Token"; Blob)
        {
            Caption = 'OneDrive Access Token';
            DataClassification = CustomerContent;
        }
        field(95119; "OneDrive Refresh Token"; Blob)
        {
            Caption = 'OneDrive Refresh Token';
            DataClassification = CustomerContent;
        }
        field(95120; "OneDrive Token Expiration"; DateTime)
        {
            Caption = 'OneDrive Token Expiration';
            DataClassification = CustomerContent;
        }
        field(95134; "Url Api OneDrive"; Text[250])
        {
            Caption = 'OneDrive API URL';
            DataClassification = CustomerContent;
        }

        // Campos específicos para DropBox
        field(95122; "DropBox App Key"; Text[250])
        {
            Caption = 'DropBox App Key';
            DataClassification = CustomerContent;
        }
        field(95123; "DropBox App Secret"; Text[250])
        {
            Caption = 'DropBox App Secret';
            DataClassification = CustomerContent;
        }
        field(95124; "DropBox Access Token"; Blob)
        {
            Caption = 'DropBox Access Token';
            DataClassification = CustomerContent;
        }
        field(95125; "DropBox Refresh Token"; Text[1024])
        {
            Caption = 'DropBox Refresh Token';
            DataClassification = CustomerContent;
        }
        field(95126; "DropBox Token Expiration"; DateTime)
        {
            Caption = 'DropBox Token Expiration';
            DataClassification = CustomerContent;
        }

        field(95133; "Url Api DropBox"; Text[250])
        {
            Caption = 'DropBox API URL';
            DataClassification = CustomerContent;
        }

        // Campos específicos para Strapi
        field(95128; "Strapi Base URL"; Text[250])
        {
            Caption = 'Strapi Base URL';
            DataClassification = CustomerContent;
        }
        field(95129; "Strapi API Token"; Text[1024])
        {
            Caption = 'Strapi API Token';
            DataClassification = CustomerContent;
        }
        field(95130; "Strapi Username"; Text[100])
        {
            Caption = 'Strapi Username';
            DataClassification = CustomerContent;
        }
        field(95131; "Strapi Password"; Text[100])
        {
            Caption = 'Strapi Password';
            DataClassification = CustomerContent;
        }
        field(95132; "Strapi Collection Name"; Text[100])
        {
            Caption = 'Strapi Collection Name';
            DataClassification = CustomerContent;
        }
        field(95136; "Code Ondrive"; Blob)
        {
            Caption = 'OneDrive Code';
            DataClassification = CustomerContent;
        }
        field(95137; "Code DropBox"; Text[1024])
        {
            Caption = 'DropBox Code';
            DataClassification = CustomerContent;
        }
        field(95138; "Code GoogleDrive"; Text[1024])
        {
            Caption = 'GoogleDrive Code';
            DataClassification = CustomerContent;
        }
        field(95139; "Code SharePoint"; Text[1024])
        {
            Caption = 'SharePoint Code';
            DataClassification = CustomerContent;
        }
        field(95140; "SharePoint Access Token"; Blob)
        {
            Caption = 'SharePoint Access Token';
            DataClassification = CustomerContent;
        }
        field(95141; "SharePoint Refresh Token"; Blob)
        {
            Caption = 'SharePoint Refresh Token';
            DataClassification = CustomerContent;
        }
        field(95142; "SharePoint Token Expiration"; DateTime)
        {
            Caption = 'SharePoint Token Expiration';
            DataClassification = CustomerContent;
        }
        field(95145; "SharePoint Tenant ID"; Text[250])
        {
            Caption = 'SharePoint Tenant ID';
            DataClassification = CustomerContent;
        }
        field(95146; "SharePoint Client ID"; Text[250])
        {
            Caption = 'SharePoint Client ID';
            DataClassification = CustomerContent;
        }
        field(95147; "SharePoint Client Secret"; Text[250])
        {
            Caption = 'SharePoint Client Secret';
            DataClassification = CustomerContent;
        }
        field(95148; "Url Api SharePoint"; Text[250])
        {
            Caption = 'SharePoint API URL';
            DataClassification = CustomerContent;
        }
        field(95149; "SharePoint Site ID"; Text[250])
        {
            Caption = 'SharePoint Site ID';
            DataClassification = CustomerContent;
        }
        field(95150; "OneDrive Site ID"; Text[250])
        {
            Caption = 'OneDrive Site ID';
            DataClassification = CustomerContent;
        }
        field(95151; "OneDrive Site Url"; Text[250])
        {
            Caption = 'OneDrive Site Url';
            DataClassification = CustomerContent;
        }
        field(95152; "Google Shared Drive ID"; Text[250])
        {
            Caption = 'Google Shared Drive ID';
            DataClassification = CustomerContent;
            trigger OnValidate()
            var
                GoogleManager: Codeunit "Google Drive Manager";
            begin
                If (Rec."Google Shared Drive ID" <> '') and (xRec."Google Shared Drive ID" <> Rec."Google Shared Drive ID")
                then
                    "Google Shared Drive Name" := GoogleManager.RecuperarDriveName(Rec."Google Shared Drive ID");
            end;
        }
        field(95153; "Google Shared Drive Name"; Text[250])
        {
            Caption = 'Google Shared Drive Name';
            DataClassification = CustomerContent;
            trigger OnValidate()
            var
                GoogleManager: Codeunit "Google Drive Manager";
            begin
                If (Rec."Google Shared Drive Name" <> '') and (xRec."Google Shared Drive Name" <> Rec."Google Shared Drive Name")
                and (xRec."Google Shared Drive Name" <> '') and (Rec."Google Shared Drive ID" <> '') then
                    "Google Shared Drive ID" := GoogleManager.RenameDriveName("Google Shared Drive Name", Rec."Google Shared Drive ID");
            end;
        }
        field(95154; "Use Google Drive Viewer"; Boolean)
        {
            Caption = 'Use Google Drive Viewer';
            DataClassification = CustomerContent;
            InitValue = false;
            ToolTip = 'If enabled, Office and Google native files are previewed with the Google Drive viewer (browser Google account required). If disabled, files are downloaded or exported to PDF/image via API and shown in the Business Central viewer.';
        }
        field(95143; "Use Surf Doc Viewer"; Boolean)
        {
            Caption = 'Use Surf viewer';
            DataClassification = CustomerContent;
            InitValue = false;
            ToolTip = 'If enabled, attachments are previewed with the Surf document viewer instead of the built-in Business Central viewer. Leave disabled to keep the current viewer.';
        }
        field(95144; "Surf Doc Viewer URL"; Text[250])
        {
            Caption = 'Surf viewer URL';
            DataClassification = CustomerContent;
            ToolTip = 'Base URL of the Surf document viewer. Empty uses https://documentos.malla.es.';
        }

    }

    procedure GetTokenGoogleDrive(): Text
    begin
        exit("Token GoogleDrive");
    end;

    procedure SetTokenGoogleDrive(NewToken: Text)
    begin
        "Token GoogleDrive" := NewToken;
    end;

    procedure GetRefreshTokenGoogleDrive(): Text
    begin
        exit("Refresh Token GoogleDrive");
    end;

    procedure GetTokenOndrive(): Text
    begin

    end;

    procedure SetCodeOndrive(NewCode: Text)
    var
        OutStream: OutStream;
    begin
        Clear("Code Ondrive");
        if NewCode = '' then begin
            Modify();
            exit;
        end;
        "Code Ondrive".CreateOutStream(OutStream, TextEncoding::UTF8);
        OutStream.WriteText(NewCode);
        Modify();
    end;

    procedure GetCodeOndrive(): Text
    var
        TypeHelper: Codeunit "Type Helper";
        InStream: InStream;
    begin
        CalcFields("Code Ondrive");
        if not "Code Ondrive".HasValue then
            exit('');
        "Code Ondrive".CreateInStream(InStream, TextEncoding::UTF8);
        exit(TypeHelper.TryReadAsTextWithSepAndFieldErrMsg(InStream, TypeHelper.LFSeparator(), FieldName("Code Ondrive")));
    end;

    procedure SetTokenDropbox(NewTokenDropbox: Text)
    var
        OutStream: OutStream;
    begin
        Clear("DropBox Access Token");
        "DropBox Access Token".CreateOutStream(OutStream, TEXTENCODING::UTF8);
        OutStream.WriteText(NewTokenDropbox);
        Modify();
    end;

    procedure GetTokenDropbox() TokenDropbox: Text
    var
        TypeHelper: Codeunit "Type Helper";
        InStream: InStream;
    begin
        CalcFields("DropBox Access Token");
        "DropBox Access Token".CreateInStream(InStream, TEXTENCODING::UTF8);
        exit(TypeHelper.TryReadAsTextWithSepAndFieldErrMsg(InStream, TypeHelper.LFSeparator(), FieldName("DropBox Access Token")));
    end;

    var
        DeleteRootFolderMsg: Label 'Are you sure you want to delete root folder?';
        RenameRootFolderMsg: Label 'Are you sure you want to rename root folder?';

}