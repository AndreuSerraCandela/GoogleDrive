/// <summary>
/// Page PDF Viewer Part (ID 50012).
/// </summary>
page 95123 "PDF Viewer Part Google Drive" //extends "PDF Viewer Part"

{

    Caption = 'Document Viewer';
    PageType = CardPart;
    DeleteAllowed = false;
    InsertAllowed = false;
    LinksAllowed = false;
    RefreshOnActivate = true;
    Permissions = tabledata "Company Information" = RIMD,
                  tabledata "Document Attachment" = RIMD,
                  tabledata "Name/Value Buffer" = RIMD,
                  tabledata "Google Drive Folder Mapping" = RIMD;
    layout
    {
        area(content)
        {
            group(Group1)
            {
                ShowCaption = false;
                Visible = ShowClassicViewer;
                usercontrol(PDFViewer1; "PDFV PDF Viewer")
                {
                    ApplicationArea = All;

                    trigger ControlAddinReady()
                    var
                        URL: Text;
                        StorageProvider: Enum "Data Storage Provider";
                        DriveType: Text;
                    begin
                        IsControlAddInReady := true;
                        if PDFStorageT.IsEmpty() then begin
                            ShowEmptySelectedViewer();
                            exit;
                        end;
                        GetStorageInfo(PDFStorageT, URL, StorageProvider, DriveType);
                        if URL <> '' then
                            SetPDFDocumentUrl(URL, 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF))
                        else
                            SetPDFDocument(GetPDFAsTxt(PDFStoraget), 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF), '', '');
                    end;

                    trigger onView()
                    begin
                        RunFullView(PDFStoraget);
                    end;

                    trigger OnSiguiente()
                    var
                        Url: Text;
                        StorageProvider: Enum "Data Storage Provider";
                        DriveType: Text;
                    begin
                        a += 1;
                        if pdfstoraget.next() = 0 then begin
                            If Not pdfstoraget.findlast() then exit;
                            a := PDFStoraget.Count;
                        end;
                        GetStorageInfo(PDFStorageT, Url, StorageProvider, DriveType);
                        if Url <> '' then
                            SetPDFDocumentUrl(Url, 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF))
                        else
                            SetPDFDocument(GetPDFAsTxt(PDFStoraget), 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF), '', '');
                    end;

                    trigger OnAnterior()
                    var
                        Url: Text;
                        StorageProvider: Enum "Data Storage Provider";
                        DriveType: Text;
                    begin
                        a -= 1;
                        if pdfstoraget.Next(-1) = 0 then begin
                            pdfstoraget.findfirst();
                            a := 1;
                        end;
                        GetStorageInfo(PDFStorageT, Url, StorageProvider, DriveType);
                        if Url <> '' then
                            SetPDFDocumentUrl(Url, 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF))
                        else
                            SetPDFDocument(GetPDFAsTxt(PDFStoraget), 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF), '', '');
                    end;

                    trigger OnDownload()
                    var
                        PDFViewerCard: Page "PDF Viewer";
                        tempblob: Codeunit "Temp Blob";
                        DocumentStream: OutStream;
                        Base64Convert: Codeunit "Base64 Convert";
                        Int: InStream;
                        DocumentInStream: Instream;
                        FileName: Text;
                        Base64: Text;
                        FileManagement: Codeunit "File Management";
                        StorageProvider: Enum "Data Storage Provider";
                        URL: Text;
                    begin
                        iF PDFStorageT."Google Drive ID" <> '' then begin
                            URL := PDFStoraget."Google Drive ID";
                            StorageProvider := StorageProvider::"Google Drive";
                        end;
                        if PDFStoraget."Store in OneDrive" then begin
                            URL := PDFStoraget."OneDrive ID";
                            StorageProvider := StorageProvider::OneDrive;
                        end;
                        if PDFStoraget."Store in DropBox" then begin
                            URL := PDFStoraget."DropBox ID";
                            StorageProvider := StorageProvider::DropBox;
                        end;
                        if PDFStoraget."Store in Strapi" then begin
                            URL := PDFStoraget."Strapi ID";
                            StorageProvider := StorageProvider::Strapi;
                        end;
                        if URL <> '' then begin
                            TempBlob.CreateOutStream(DocumentStream);
                            If Not PDFStoraget.ToBase64StringOcr(URL, Base64, PDFStorageT."File Name", StorageProvider) then
                                exit;
                            Base64Convert.FromBase64(Base64, DocumentStream);
                            FileManagement.BLOBExport(TempBlob, PDFStorageT."File Name" + '.' + PDFStorageT."File Extension", true);
                        end;
                        if PDFStoraget.IsEmpty() then
                            exit;
                        TempBlob.CreateOutStream(DocumentStream);
                        PDFStoraget.Export(true);


                    end;

                    trigger FileUploaded(filesJson: Text)
                    begin
                        ImportUploadedJsonForSourceRecord(filesJson);
                        CurrPage.PDFViewer1.ClearFiles();
                    end;
                }
            }
            group(SurfViewerGroup)
            {
                ShowCaption = false;
                Visible = ShowSurfViewer;
                usercontrol(SurfViewer; "GDrive Surf Doc Viewer")
                {
                    ApplicationArea = All;

                    trigger ControlAddinReady()
                    var
                        URL: Text;
                        StorageProvider: Enum "Data Storage Provider";
                        DriveType: Text;
                        CompanyInfo: Record "Company Information";
                        BaseUrl: Text;
                    begin
                        IsSurfReady := true;
                        if CompanyInfo.Get() then
                            BaseUrl := CompanyInfo."Surf Doc Viewer URL";
                        if BaseUrl = '' then
                            BaseUrl := 'https://documentos.malla.es';
                        CurrPage.SurfViewer.SetBaseUrl(DelChr(BaseUrl, '>', '/'));
                        if PDFStorageT.IsEmpty() then begin
                            ShowEmptySelectedViewer();
                            exit;
                        end;
                        GetStorageInfo(PDFStorageT, URL, StorageProvider, DriveType);
                        if URL <> '' then
                            SetPDFDocumentUrl(URL, 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF))
                        else
                            SetPDFDocument(GetPDFAsTxt(PDFStoraget), 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF), '', '');
                    end;

                    trigger OnSurfError(ErrorText: Text)
                    begin
                        Message(SurfViewerErrorLbl, ErrorText);
                    end;

                    trigger onView()
                    begin
                        RunFullView(PDFStoraget);
                    end;

                    trigger OnSiguiente()
                    var
                        Url: Text;
                        StorageProvider: Enum "Data Storage Provider";
                        DriveType: Text;
                    begin
                        a += 1;
                        if pdfstoraget.next() = 0 then begin
                            If Not pdfstoraget.findlast() then exit;
                            a := PDFStoraget.Count;
                        end;
                        GetStorageInfo(PDFStorageT, Url, StorageProvider, DriveType);
                        if Url <> '' then
                            SetPDFDocumentUrl(Url, 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF))
                        else
                            SetPDFDocument(GetPDFAsTxt(PDFStoraget), 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF), '', '');
                    end;

                    trigger OnAnterior()
                    var
                        Url: Text;
                        StorageProvider: Enum "Data Storage Provider";
                        DriveType: Text;
                    begin
                        a -= 1;
                        if pdfstoraget.Next(-1) = 0 then begin
                            pdfstoraget.findfirst();
                            a := 1;
                        end;
                        GetStorageInfo(PDFStorageT, Url, StorageProvider, DriveType);
                        if Url <> '' then
                            SetPDFDocumentUrl(Url, 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF))
                        else
                            SetPDFDocument(GetPDFAsTxt(PDFStoraget), 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF), '', '');
                    end;

                    trigger OnDownload()
                    begin
                        PDFStoraget.Export(true);
                    end;

                    trigger FileUploaded(filesJson: Text)
                    begin
                        ImportUploadedJsonForSourceRecord(filesJson);
                    end;
                }
            }

        }
    }
    trigger OnOpenPage()
    var
        ViewerClient: Codeunit "Doc. Attachment Mgmt. GDrive";
    begin
        a := 1;
        UseSurfViewer := ViewerClient.UseSurfViewer();
        ShowClassicViewer := not UseSurfViewer;
        ShowSurfViewer := UseSurfViewer;
        SetRecord();
    end;

    local procedure GetPDFAsTxt(PDFStorage: Record "Document Attachment"): Text
    var
        Base64Convert: Codeunit "Base64 Convert";
        TempBlob: Codeunit "Temp Blob";
        Int: InStream;
        DocumentStream: OutStream;
    begin
        TempBlob.CreateOutStream(DocumentStream);
        PDFStorage."Document Reference ID".ExportStream(DocumentStream);
        TempBlob.CreateInStream(Int);


        exit(Base64Convert.ToBase64(Int));
    end;

    local procedure ImportUploadedJsonForSourceRecord(filesJson: Text)
    var
        DocAttachmentMgmtGDrive: Codeunit "Doc. Attachment Mgmt. GDrive";
    begin
        DocAttachmentMgmtGDrive.UploadFilesJsonForRecordId(filesJson, gSourceRecordId);
        SetRecord();
        CurrPage.Update(false);
    end;

    local procedure SetPDFDocument(PDFAsTxt: Text; i: Integer; Pdf: Boolean; Url: Text; driveType: Text);
    var
        IsVisible: Boolean;
    begin
        if PDFAsTxt = '' then begin
            ShowEmptySelectedViewer();
            exit;
        end;
        if UseSurfViewer then begin
            LoadSurfEmbed(PDFAsTxt, PDFStorageT."File Name", PDFStorageT."File Extension");
            exit;
        end;
        IsVisible := PDFAsTxt <> '';
        case i of
            1:
                begin
                    VisibleControl1 := IsVisible;
                    if not IsVisible or not IsControlAddInReady then
                        exit;
                    CurrPage.PDFViewer1.SetVisible(IsVisible);
                    If Pdf then
                        CurrPage.PDFViewer1.LoadPDF(PDFAsTxt, true)
                    else begin
                        case PDFStorageT."File Type" of
                            PDFStorageT."File Type"::PDF:
                                CurrPage.PDFViewer1.LoadOtros(PDFAsTxt, true, 'pdf', Url, driveType);
                            PDFStorageT."File Type"::Image:
                                CurrPage.PDFViewer1.LoadOtros(PDFAsTxt, true, 'image', Url, driveType);
                            PDFStorageT."File Type"::Word:
                                CurrPage.PDFViewer1.LoadOtros(PDFAsTxt, true, 'word', Url, driveType);
                            PDFStorageT."File Type"::Excel:
                                CurrPage.PDFViewer1.LoadOtros(PDFAsTxt, true, 'excel', Url, driveType);
                            PDFStorageT."File Type"::PowerPoint:
                                CurrPage.PDFViewer1.LoadOtros(PDFAsTxt, true, 'powerpoint', Url, driveType);
                        end;
                    end;
                    CurrPage.PDFViewer1.Fichero(a);
                    CurrPage.PDFViewer1.Ficheros(PDFStoraget.Count);
                end;

        end;

    end;

    local procedure ShowEmptySelectedViewer()
    begin
        if UseSurfViewer then
            ShowEmptySurfViewer()
        else
            ShowEmptyClassicViewer();
    end;

    local procedure ShowEmptyClassicViewer()
    begin
        VisibleControl1 := true;
        if IsSurfReady then
            CurrPage.SurfViewer.SetVisible(false);
        if not IsControlAddInReady then
            exit;
        CurrPage.PDFViewer1.SetVisible(true);
        CurrPage.PDFViewer1.ShowEmpty();
    end;

    local procedure ShowEmptySurfViewer()
    var
        ViewerClient: Codeunit "Doc. Attachment Mgmt. GDrive";
    begin
        VisibleControl1 := true;
        if IsControlAddInReady then
            CurrPage.PDFViewer1.SetVisible(false);
        if not IsSurfReady then
            exit;
        CurrPage.SurfViewer.SetVisible(true);
        CurrPage.SurfViewer.LoadEmbed(ViewerClient.EmptySurfEmbedUrl());
    end;

    local procedure SetPDFDocumentUrl(PDFAsTxt: Text; i: Integer; Pdf: Boolean);
    var
        IsVisible: Boolean;
        Base64: Text;
        StorageProvider: Enum "Data Storage Provider";
        UrlProvider: Text;
        URL: Text;
        DriveType: Text;
        OneDriveManager: Codeunit "OneDrive Manager";
        GoogleDriveManager: Codeunit "Google Drive Manager";
        CompanyInfo: Record "Company Information";
        UseGoogleDriveViewer: Boolean;
    begin
        GetStorageInfo(PDFStorageT, URL, StorageProvider, DriveType);
        if PDFAsTxt = '' then
            PDFAsTxt := URL;
        UrlProvider := URL;

        if UseSurfViewer then begin
            if not PDFStorageT.ToBase64StringOcr(PDFAsTxt, Base64, PDFStorageT."File Name", StorageProvider) then begin
                Base64 := GetPDFAsTxt(PDFStorageT);
                if Base64 = '' then begin
                    Message(SurfDownloadFailedLbl);
                    exit;
                end;
            end;
            LoadSurfEmbed(Base64, PDFStorageT."File Name", PDFStorageT."File Extension");
            exit;
        end;

        if (DriveType = 'onedrive') and (not Pdf) then
            case PDFStorageT."File Type" of
                PDFStorageT."File Type"::Word, PDFStorageT."File Type"::Excel, PDFStorageT."File Type"::PowerPoint:
                    begin
                        Base64 := OneDriveManager.GetPdfBase64(PDFAsTxt);
                        if Base64 <> '' then
                            Pdf := true;
                    end;
            end;

        // Google Drive without web viewer: API download/export → BC viewer (no browser Google account).
        if DriveType = 'google' then begin
            if CompanyInfo.Get() then
                UseGoogleDriveViewer := CompanyInfo."Use Google Drive Viewer";
            if not UseGoogleDriveViewer then begin
                if PDFStorageT."File Type" <> PDFStorageT."File Type"::Image then
                    if PDFStorageT."File Type" <> PDFStorageT."File Type"::PDF then begin
                        Base64 := GoogleDriveManager.GetPdfBase64(PDFAsTxt, PDFStorageT."File Type");
                        if Base64 <> '' then
                            Pdf := true;
                    end;
                DriveType := '';
                UrlProvider := '';
            end;
        end;

        if Base64 = '' then
            if not PDFStorageT.ToBase64StringOcr(PDFAsTxt, Base64, PDFStorageT."File Name", StorageProvider) then
                exit;

        IsVisible := Base64 <> '';
        case i of
            1:
                begin
                    VisibleControl1 := IsVisible;
                    if not IsVisible or not IsControlAddInReady then
                        exit;
                    CurrPage.PDFViewer1.SetVisible(IsVisible);
                    If Pdf then
                        CurrPage.PDFViewer1.LoadPDF(Base64, true)
                    else begin
                        case PDFStorageT."File Type" of
                            PDFStorageT."File Type"::PDF:
                                CurrPage.PDFViewer1.LoadOtros(Base64, true, 'pdf', DriveType, UrlProvider);
                            PDFStorageT."File Type"::Image:
                                CurrPage.PDFViewer1.LoadOtros(Base64, true, 'image', DriveType, UrlProvider);
                            PDFStorageT."File Type"::Word:
                                CurrPage.PDFViewer1.LoadOtros(Base64, true, 'word', DriveType, UrlProvider);
                            PDFStorageT."File Type"::Excel:
                                CurrPage.PDFViewer1.LoadOtros(Base64, true, 'excel', DriveType, UrlProvider);
                            PDFStorageT."File Type"::PowerPoint:
                                CurrPage.PDFViewer1.LoadOtros(Base64, true, 'powerpoint', DriveType, UrlProvider);
                            PDFStorageT."File Type"::XML:
                                CurrPage.PDFViewer1.LoadOtros(Base64, true, 'xml', DriveType, UrlProvider);
                        end;
                    end;
                    CurrPage.PDFViewer1.Fichero(a);
                    CurrPage.PDFViewer1.Ficheros(PDFStoraget.Count);


                end;
        end;
    end;

    local procedure SetRecord()
    var

        HandleErr: Boolean;
        i: Integer;
        RecRef: RecordRef;
        DocTypeS: Enum "Sales Document Type";
        FolderMapping: Record "Google Drive Folder Mapping";
        GoogleDriveManager: Codeunit "Google Drive Manager";
        Id: Text;
        SubFolder: Text;
        Path: Text;
        DocTypeD: Enum "Purchase Document Type";
        PDFStorage: Record "Document Attachment";
        FileList: Record "Name/Value Buffer" temporary;
        Instream: InStream;
        DataStorageProvider: Enum "Data Storage Provider";
        DocAttachmentMgmtGDrive: Codeunit "Doc. Attachment Mgmt. GDrive";
        OneDriveManager: Codeunit "OneDrive Manager";
        DropBoxManager: Codeunit "DropBox Manager";
        StrapiManager: Codeunit "Strapi Manager";
        URL: Text;
        StorageProvider: Enum "Data Storage Provider";
        DriveType: Text;

    begin
        DataStorageProvider := DocAttachmentMgmtGDrive.GetDataStorageProvider();
        //Clear(PDFStorageArray);
        Clear(VisibleControl1);
        Clear(VisibleControl2);
        Clear(VisibleControl3);
        Clear(VisibleControl4);
        Clear(VisibleControl5);
        //PDFStorage.SetRange("Source Record ID", gSourceRecordId);
        //
        if gSourceRecordId.TableNo = 0 Then begin
            ShowEmptySelectedViewer();
            exit;
        end;
        If Not RecRef.Get(gSourceRecordId) then begin
            ShowEmptySelectedViewer();
            exit;
        end;
        case DataStorageProvider of
            DataStorageProvider::"Google Drive":
                GoogleDriveManager.GetFolderMapping(gSourceRecordId.TableNo, Id);
            DataStorageProvider::OneDrive:
                OneDriveManager.GetFolderMapping(gSourceRecordId.TableNo, Id);
            DataStorageProvider::DropBox:
                DropBoxManager.GetFolderMapping(gSourceRecordId.TableNo, Id);
            DataStorageProvider::Strapi:
                StrapiManager.GetFolderMapping(gSourceRecordId.TableNo, Id);
        end;
        PDFStorage.SetRange("Table ID", gSourceRecordId.TableNo);
        Case gSourceRecordId.TableNo of
            Database::Customer, Database::Vendor, Database::Item, Database::"Bank Account", Database::"G/L Account", Database::"Fixed Asset", Database::Employee, Database::Job, Database::Resource:
                begin

                    PDFStorage.SetRange("No.", RecRef.Field(1).Value);
                    SubFolder := ObtenerSubfolder(gSourceRecordId.TableNo, RecRef.Field(1).Value, 0D, SubFolder, Path);
                end;
            36:
                begin
                    DocTypeS := RecRef.Field(1).Value;
                    PDFStorage.SetRange("No.", RecRef.Field(3).Value);
                    SubFolder := ObtenerSubfolder(gSourceRecordId.TableNo, RecRef.Field(3).Value, RecRef.Field(20).Value, SubFolder, Path);
                    Case DocTypeS of
                        DocTypeS::"Blanket Order":
                            PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::"Blanket Order");
                        DocTypeS::"Credit Memo":
                            PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::"Credit Memo");
                        DocTypeS::Order:
                            PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::Order);
                        DocTypeS::Quote:
                            PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::Quote);
                        DocTypeS::Invoice:
                            PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::Invoice);
                        DocTypeS::"Return Order":
                            PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::"Return Order");
                    End;
                end;
            38:
                begin
                    PDFStorage.SetRange("No.", RecRef.Field(3).Value);
                    SubFolder := ObtenerSubfolder(gSourceRecordId.TableNo, RecRef.Field(3).Value, RecRef.Field(20).Value, SubFolder, Path);
                    DocTyped := RecRef.Field(1).Value;
                    Case DocTyped of
                        DocTyped::"Blanket Order":
                            PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::"Blanket Order");
                        DocTyped::"Credit Memo":
                            PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::"Credit Memo");
                        DocTyped::Order:
                            PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::Order);
                        DocTyped::Quote:
                            PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::Quote);
                        DocTyped::Invoice:
                            PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::Invoice);
                        DocTyped::"Return Order":
                            PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::"Return Order");
                    End;
                end;
            110, 112, 114, 120, 122, 124:
                begin
                    PDFStorage.SetRange("No.", RecRef.Field(3).Value);
                    SubFolder := ObtenerSubfolder(gSourceRecordId.TableNo, RecRef.Field(3).Value, RecRef.Field(20).Value, SubFolder, Path);
                end;
            // 112:
            //     begin
            //         PDFStorage.SetRange("No.", RecRef.Field(3).Value);
            //         SubFolder := ObtenerSubfolder(gSourceRecordId.TableNo, RecRef.Field(3).Value, RecRef.Field(20).Value, SubFolder, Path);
            //     end;
            // 114:
            //     begin
            //         PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::"Credit Memo");
            //         SubFolder := ObtenerSubfolder(gSourceRecordId.TableNo, RecRef.Field(3).Value, RecRef.Field(20).Value, SubFolder, Path);
            //     end;
            // 122:
            //     begin
            //         PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::Invoice);
            //         SubFolder := ObtenerSubfolder(gSourceRecordId.TableNo, RecRef.Field(3).Value, RecRef.Field(20).Value, SubFolder, Path);
            //     end;
            // 144:
            //     begin
            //         PDFStorage.SetRange("Document Type", PDFStorage."Document Type"::"Credit Memo");
            //         SubFolder := ObtenerSubfolder(gSourceRecordId.TableNo, RecRef.Field(3).Value, RecRef.Field(20).Value, SubFolder, Path);
            //     end;
            1173:
                begin
                    PDFStorage.SetRange(ID, RecRef.Field(PDFStorage.FieldNo("ID")).Value);
                    PDFStorage.SetRange("Table ID", RecRef.Field(PDFStorage.FieldNo("Table ID")).Value);
                    PDFStorage.SetRange("No.", RecRef.Field(PDFStorage.FieldNo("No.")).Value);
                    PDFStorage.SetRange("Line No.", RecRef.Field(PDFStorage.FieldNo("Line No.")).Value);
                    PDFStorage.SetRange("Document Type", RecRef.Field(PDFStorage.FieldNo("Document Type")).Value);
                    SubFolder := ObtenerSubfolder(RecRef.Field(PDFStorage.FieldNo("Table ID")).Value, RecRef.Field(PDFStorage.FieldNo("No.")).Value, RecRef.Field(PDFStorage.FieldNo("Line No.")).Value, SubFolder, Path);
                end;



        end;
        //
        IF SubFolder <> '' then begin
            case DataStorageProvider of
                DataStorageProvider::"Google Drive":
                    begin
                        Id := GoogleDriveManager.CreateFolderStructure(Id, SubFolder);
                        GoogleDriveManager.ListFolder(Id, FileList, true);
                    end;
                DataStorageProvider::OneDrive:
                    begin
                        IF SubFolder <> '' then begin
                            Id := OneDriveManager.CreateFolderStructure(Id, SubFolder);
                            Path += SubFolder + '/'
                        end;
                        OneDriveManager.ListFolder(Id, FileList, true);

                    end;
                DataStorageProvider::DropBox:
                    begin
                        Id := DropBoxManager.CreateSubfolderStructure(Id, SubFolder);
                        DropBoxManager.ListFolder(Id, FileList, true);
                    end;
                DataStorageProvider::Strapi:
                    begin
                        Id := StrapiManager.CreateSubfolderStructure(Id, SubFolder);
                        StrapiManager.ListFolder(Id, FileList, true);
                    end;
            end;
        end;


        FileList.SetFilter("Name", '*.pdf');
        VisibleControl1 := false;
        if PDFStorage.FindSet() then VisibleControl1 := true;
        PDFStorageT.DeleteAll();
        If PDFStorage.FindSet() then
            repeat
                PDFStorageT := PDFStorage;
                if not PDFStorageT.WritePermission() then Error(MisisinDocActchPermision);
                if PDFStorageT.Insert() Then;
            until (PDFStorage.Next() = 0);
        a := 0;
        If PDFStorageT.FindLast() then a := PDFStorageT.id;
        Case gSourceRecordId.TableNo of
            36, 38:
                Begin
                    if FileList.FindFirst() then
                        repeat
                            PDFStorageT.init;
                            a += 1;
                            PDFStorageT.id := a;
                            PDFStorageT."Table ID" := gSourceRecordId.TableNo;
                            PDFStorageT."No." := RecRef.Field(3).Value;
                            PDFStorageT."Document Type" := RecRef.Field(1).Value;
                            PDFStorageT."Google Drive ID" := FileList."Google Drive ID";
                            PDFStorageT."File Type" := PDFStorageT."File Type"::PDF;
                            PDFStorageT."File Name" := FileList."Name";
                            PDFStorageT."Store in Google Drive" := True;
                            VisibleControl1 := true;
                            if not PDFStorageT.WritePermission() then Error(MisisinDocActchPermision);
                            PDFStorageT.Insert();

                        until FileList.Next() = 0;
                end;
            Database::Customer, Database::Vendor, Database::Item, Database::"Bank Account", Database::"G/L Account", Database::"Fixed Asset", Database::Employee, Database::Job, Database::Resource:
                begin
                    if FileList.FindFirst() then
                        repeat
                            PDFStorageT.init;
                            a += 1;
                            PDFStorageT.id := a;
                            PDFStorageT."Table ID" := gSourceRecordId.TableNo;
                            PDFStorageT."No." := RecRef.Field(1).Value;
                            PDFStorageT."Google Drive ID" := FileList."Google Drive ID";
                            PDFStorageT."File Type" := PDFStorageT."File Type"::PDF;
                            PDFStorageT."File Name" := FileList."Name";
                            PDFStorageT."Store in Google Drive" := True;
                            VisibleControl1 := true;
                            if not PDFStorageT.WritePermission() then Error(MisisinDocActchPermision);
                            PDFStorageT.Insert();
                        until FileList.Next() = 0;
                end;
            110, 112, 114, 120, 122, 124:
                begin
                    if FileList.FindFirst() then
                        repeat
                            PDFStorageT.init;
                            a += 1;
                            PDFStorageT.id := a;
                            PDFStorageT."Table ID" := gSourceRecordId.TableNo;
                            PDFStorageT."No." := RecRef.Field(3).Value;
                            PDFStorageT."Google Drive ID" := FileList."Google Drive ID";
                            PDFStorageT."File Type" := PDFStorageT."File Type"::PDF;
                            PDFStorageT."File Name" := FileList."Name";
                            PDFStorageT."Store in Google Drive" := True;
                            VisibleControl1 := true;
                            if not PDFStorageT.WritePermission() then Error(MisisinDocActchPermision);
                            PDFStorageT.Insert();
                        until FileList.Next() = 0;
                end;
        end;
        commit;
        PDFStorageT.SetRange("File Type", PDFStorageT."File Type"::PDF);
        if PDFStorageT.FindFirst() then begin
            GetStorageInfo(PDFStorageT, URL, StorageProvider, DriveType);
            if URL <> '' then
                SetPDFDocumentUrl(URL, 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF))
            else
                SetPDFDocument(GetPDFAsTxt(PDFStoraget), 1, (PDFStorageT."File Type" = PDFStorageT."File Type"::PDF), '', '');
        end else
            ShowEmptySelectedViewer();
        // SetPDFDocument(GetPDFAsTxt(PDFStorageArray[1]), 1);
        // SetPDFDocument(GetPDFAsTxt(PDFStorageArray[2]), 2);
        // SetPDFDocument(GetPDFAsTxt(PDFStorageArray[3]), 3);
        // SetPDFDocument(GetPDFAsTxt(PDFStorageArray[4]), 4);
        // SetPDFDocument(GetPDFAsTxt(PDFStorageArray[5]), 5);
    end;

    /// <summary>
    /// SetRecord.
    /// </summary>
    /// <param name="SourceRecordID">RecordId.</param>
    procedure SetRecord(SourceRecordID: RecordId)
    begin
        gSourceRecordId := SourceRecordID;
        SetRecord();
    end;



    local procedure RunFullView(PDFStorage: Record "Document Attachment")
    var
        PDFViewerCard: Page "PDF Viewer";
        tempblob: Codeunit "Temp Blob";
        DocumentStream: OutStream;
        Base64Convert: Codeunit "Base64 Convert";
        Base64: Text;
        Int: InStream;
        StorageProvider: Enum "Data Storage Provider";
        URL: Text;
        GoogleDriveManager: Codeunit "Google Drive Manager";
        CompanyInfo: Record "Company Information";
        UseGoogleDriveViewer: Boolean;
        PreviewFailedErr: Label 'The file could not be previewed in Business Central.';
        ViewerClient: Codeunit "Doc. Attachment Mgmt. GDrive";
    begin
        if PDFStorage."Google Drive iD" <> '' then begin
            URL := PDFStorage."Google Drive ID";
            StorageProvider := StorageProvider::"Google Drive";
        end;
        if PDFStorage."Store in OneDrive" then begin
            URL := PDFStorage."OneDrive ID";
            StorageProvider := StorageProvider::OneDrive;
        end;
        if PDFStorage."Store in DropBox" then begin
            URL := PDFStorage."DropBox ID";
            StorageProvider := StorageProvider::DropBox;
        end;
        if PDFStorage."Store in Strapi" then begin
            URL := PDFStorage."Strapi ID";
            StorageProvider := StorageProvider::Strapi;
        end;

        if UseSurfViewer then begin
            if URL <> '' then begin
                if not PDFStorage.ToBase64StringOcr(URL, Base64, PDFStorage."File Name", StorageProvider) then
                    Base64 := GetPDFAsTxt(PDFStorage);
            end else begin
                if PDFStorage.IsEmpty() then
                    exit;
                TempBlob.CreateOutStream(DocumentStream);
                PDFStorage."Document Reference ID".ExportStream(DocumentStream);
                TempBlob.CreateInStream(Int);
                Base64 := Base64Convert.ToBase64(Int);
            end;
            if Base64 = '' then begin
                Message(SurfDownloadFailedLbl);
                exit;
            end;
            ViewerClient.RunExpandedViewer(PDFStorage."File Name", PDFStorage."File Extension", Base64);
            exit;
        end;

        if (StorageProvider = StorageProvider::"Google Drive") and (PDFStorage."File Extension" <> 'pdf') then begin
            if CompanyInfo.Get() then
                UseGoogleDriveViewer := CompanyInfo."Use Google Drive Viewer";
            if not UseGoogleDriveViewer and (PDFStorage."File Type" <> PDFStorage."File Type"::Image) then begin
                Base64 := GoogleDriveManager.GetPdfBase64(PDFStorage."Google Drive ID", PDFStorage."File Type");
                if Base64 = '' then
                    Error(PreviewFailedErr);
                PDFViewerCard.LoadPdfFromBlob(Base64);
                PDFViewerCard.Run();
                exit;
            end;
        end;
        if URL <> '' then begin
            If Not PDFStorage.ToBase64StringOcr(URL, Base64, PDFStorage."File Name", StorageProvider) then
                exit;
            PDFViewerCard.LoadPdfFromBlob(Base64);
        end
        else begin
            if PDFStorage.IsEmpty() then
                exit;

            TempBlob.CreateOutStream(DocumentStream);
            PDFStorage."Document Reference ID".ExportStream(DocumentStream);
            TempBlob.CreateInStream(Int);
            PDFViewerCard.LoadPdfFromBlob(Base64Convert.ToBase64(Int));
        end;
        PDFViewerCard.Run();

    end;

    local procedure GetStorageInfo(DocumentAttachment: Record "Document Attachment"; var URL: Text; var StorageProvider: Enum "Data Storage Provider"; var DriveType: Text)
    begin
        URL := '';
        DriveType := '';
        if DocumentAttachment."Store in Google Drive" then begin
            URL := DocumentAttachment."Google Drive ID";
            StorageProvider := StorageProvider::"Google Drive";
            DriveType := 'google';
        end;
        if DocumentAttachment."Store in OneDrive" then begin
            URL := DocumentAttachment."OneDrive ID";
            StorageProvider := StorageProvider::OneDrive;
            DriveType := 'onedrive';
        end;
        if DocumentAttachment."Store in DropBox" then begin
            URL := DocumentAttachment."DropBox ID";
            StorageProvider := StorageProvider::DropBox;
            DriveType := 'dropbox';
        end;
        if DocumentAttachment."Store in Strapi" then begin
            URL := DocumentAttachment."Strapi ID";
            StorageProvider := StorageProvider::Strapi;
            DriveType := 'strapi';
        end;
        if DocumentAttachment."Store in SharePoint" then begin
            URL := DocumentAttachment."SharePoint ID";
            StorageProvider := StorageProvider::SharePoint;
            DriveType := 'sharepoint';
        end;
    end;

    local procedure ObtenerSubfolder(TableNo: Integer; Value: Variant; Date: Date; var SubFolder: Text; var Path: Text): Text
    var
        FolderMapping: Record "Google Drive Folder Mapping";
        DataStorageProvider: Enum "Data Storage Provider";
        DocAttachmentMgmtGDrive: Codeunit "Doc. Attachment Mgmt. GDrive";
        Id: Text;
        GoogleDriveManager: Codeunit "Google Drive Manager";
        OneDriveManager: Codeunit "OneDrive Manager";
        DropBoxManager: Codeunit "DropBox Manager";
        StrapiManager: Codeunit "Strapi Manager";
    begin
        DataStorageProvider := DocAttachmentMgmtGDrive.GetDataStorageProvider();
        case DataStorageProvider of
            DataStorageProvider::"Google Drive":
                SubFolder := FolderMapping.CreateSubfolderPath(TableNo, Value, Date, DataStorageProvider);
            DataStorageProvider::OneDrive:
                begin
                    SubFolder := OneDriveManager.CreateFolderStructure(Id, SubFolder);
                    FolderMapping.SetRange("Table ID", TableNo);
                    if FolderMapping.FindFirst() Then Path += FolderMapping."Default Folder Name" + '/';
                    SubFolder := FolderMapping.CreateSubfolderPath(TableNo, Value, Date, DataStorageProvider);
                end;
            DataStorageProvider::DropBox:
                SubFolder := FolderMapping.CreateSubfolderPath(TableNo, Value, Date, DataStorageProvider);
            DataStorageProvider::Strapi:
                SubFolder := FolderMapping.CreateSubfolderPath(TableNo, Value, Date, DataStorageProvider);

        end;
        exit(SubFolder);
    end;

    local procedure LoadSurfEmbed(ContentBase64: Text; FileName: Text; Extension: Text)
    var
        ViewerClient: Codeunit "Doc. Attachment Mgmt. GDrive";
        EmbedUrl: Text;
        ErrorText: Text;
        i: Integer;
        DotPos: Integer;
    begin
        if not IsSurfReady then
            exit;
        ContentBase64 := ViewerClient.SanitizeContentBase64(ContentBase64);
        if ContentBase64 = '' then begin
            ShowEmptySurfViewer();
            exit;
        end;
        if Extension = '' then
            for i := StrLen(FileName) downto 1 do
                if FileName[i] = '.' then begin
                    Extension := CopyStr(FileName, i + 1);
                    break;
                end;
        if Extension = '' then
            Extension := PDFStorageT."File Extension";
        if Extension = '' then
            case PDFStorageT."File Type" of
                PDFStorageT."File Type"::PDF:
                    Extension := 'pdf';
                PDFStorageT."File Type"::Image:
                    Extension := 'jpg';
                PDFStorageT."File Type"::Word:
                    Extension := 'docx';
                PDFStorageT."File Type"::Excel:
                    Extension := 'xlsx';
                PDFStorageT."File Type"::PowerPoint:
                    Extension := 'pptx';
                PDFStorageT."File Type"::XML:
                    Extension := 'xml';
            end;
        if FileName = '' then
            FileName := PDFStorageT."File Name";
        if FileName = '' then
            FileName := 'document.' + Extension;
        DotPos := StrPos(LowerCase(FileName), '.' + LowerCase(Extension));
        if (Extension <> '') and (DotPos = 0) then
            FileName := FileName + '.' + Extension;

        if ViewerClient.TryCreateEmbedUrl(FileName, Extension, ContentBase64, EmbedUrl, ErrorText) then begin
            if StrPos(EmbedUrl, 'factbox=') = 0 then
                if StrPos(EmbedUrl, '?') > 0 then
                    EmbedUrl += '&factbox=1'
                else
                    EmbedUrl += '?factbox=1';
            CurrPage.SurfViewer.SetVisible(true);
            CurrPage.SurfViewer.LoadEmbed(EmbedUrl);
            exit;
        end;

        Message(SurfViewerErrorLbl, ErrorText);
    end;

    var
        //PDFStorageArray: array[5] of Record "Document Attachment";
        gSourceRecordId: RecordId;

        VisibleControl1: Boolean;

        VisibleControl2: Boolean;

        VisibleControl3: Boolean;

        VisibleControl4: Boolean;

        VisibleControl5: Boolean;
        PDFStorageT: Record "Document Attachment" temporary;

        IsControlAddInReady: Boolean;
        UseSurfViewer: Boolean;
        ShowClassicViewer: Boolean;
        ShowSurfViewer: Boolean;
        IsSurfReady: Boolean;
        l: Integer;
        a: Integer;
        MisisinDocActchPermision: Label 'Error: Permission to modify the Document Attachment record is missing';
        SurfDownloadFailedLbl: Label 'Could not get the file content for the Surf viewer. Check the storage connection or that the attachment still has local content.';
        SurfViewerErrorLbl: Label 'Surf viewer error: %1';
}
