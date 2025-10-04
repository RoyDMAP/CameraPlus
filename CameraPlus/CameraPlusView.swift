//
//  CameraPlusView.swift
//  CameraPlus
//
//  Created by Roy Dimapilis on 10/4/25.
//

import SwiftUI
import UIKit
import AVFoundation

struct CameraPlusView: View {
    @State private var showingPicker = false
    @State private var selectedSource: UIImagePickerController.SourceType = .photoLibrary
    @State private var originalImage: UIImage?
    @State private var processedImage: UIImage?
    
    @State private var selectedFilter: FilterOption = .noir
    @State private var intensity: Double = 0.7
    
    @State private var showSaveAlert = false
    @State private var saveMessage = ""
    @State private var showError = false
    @State private var errorMessage = ""
    
    @State private var isComparing: Bool = false
    @State private var showSavedToast: Bool = false
    
    private let processor: ImageProcessor = ImageProcessor()
    private let saver: PhotoSaver = PhotoSaver()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                sourcePickerView
                imagePreviewView
                controlsView
                Spacer(minLength: 8)
            }
            .overlay(toastOverlay)
            .navigationTitle("Camera Plus")
            .sheet(isPresented: $showingPicker) {
                ImagePicker(
                    isPresented: $showingPicker,
                    image: $originalImage,
                    sourceType: selectedSource,
                    allowsEditing: true
                )
                .onDisappear { applyFilter() }
            }
            .alert("Saved", isPresented: $showSaveAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(saveMessage)
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    // MARK: - Subviews
    
    private var sourcePickerView: some View {
        Picker("Source", selection: $selectedSource) {
            Text("Library").tag(UIImagePickerController.SourceType.photoLibrary)
            Text("Camera").tag(UIImagePickerController.SourceType.camera)
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }
    
    private var imagePreviewView: some View {
        Group {
            if originalImage != nil || processedImage != nil {
                imagePreviewContent
            } else {
                placeholderView
            }
        }
        .frame(height: 280)
        .padding(.horizontal)
    }
    
    private var imagePreviewContent: some View {
        GeometryReader { geo in
            ZStack {
                if let orig = originalImage {
                    Image(uiImage: orig)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: geo.size.width, maxHeight: geo.size.height)
                }
                
                if let edited = processedImage ?? originalImage {
                    Image(uiImage: edited)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: geo.size.width, maxHeight: geo.size.height)
                        .opacity(isComparing ? 0 : 1)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
            )
            .contentShape(Rectangle())
            .onLongPressGesture(minimumDuration: 0.01, maximumDistance: .infinity, pressing: { down in
                isComparing = down
            }, perform: {})
            .overlay(filterLabelOverlay)
        }
    }
    
    private var filterLabelOverlay: some View {
        Group {
            if processedImage != nil {
                Text(isComparing ? "Original" : selectedFilter.rawValue)
                    .font(.caption2)
                    .padding(6)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
    }
    
    private var placeholderView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.secondary.opacity(0.06))
            VStack(spacing: 8) {
                Image(systemName: "photo.on.rectangle")
                    .font(.system(size: 48))
                    .foregroundStyle(.secondary)
                Text("No image selected")
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    private var controlsView: some View {
        VStack(spacing: 12) {
            actionButtonsView
            filterPickerView
            
            if selectedFilter.supportsIntensity {
                intensitySliderView
                bottomButtonsView
            }
        }
        .padding(.horizontal)
    }
    
    private var actionButtonsView: some View {
        HStack {
            Button(action: pickImage) {
                Label(selectedSource == .camera ? "Take Photo" : "Choose Photo", systemImage: "photo")
            }
            .buttonStyle(.borderedProminent)
            
            Spacer()
            
            Button(action: saveImage) {
                Label("Save", systemImage: "tray.and.arrow.down")
            }
            .buttonStyle(.bordered)
            .disabled((processedImage ?? originalImage) == nil)
        }
    }
    
    private var filterPickerView: some View {
        HStack {
            Text("Filter")
            Spacer()
            Menu {
                Picker("Filter", selection: $selectedFilter) {
                    ForEach(FilterOption.allCases) { f in
                        Text(f.rawValue).tag(f)
                    }
                }
            } label: {
                Label(selectedFilter.rawValue, systemImage: "slider.horizontal.3")
            }
        }
    }
    
    private var intensitySliderView: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Intensity")
                Spacer()
                Text(String(format: "%.2f", intensity))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Slider(value: $intensity, in: 0...1, step: 0.01, onEditingChanged: { _ in
                applyFilter()
            })
        }
    }
    
    private var bottomButtonsView: some View {
        HStack {
            Button(role: .destructive) {
                originalImage = nil
                processedImage = nil
            } label: {
                Label("Clear", systemImage: "xmark.circle")
            }
            .disabled(originalImage == nil && processedImage == nil)
            
            Spacer()
            
            Button {
                processedImage = originalImage
            } label: {
                Label("Show Original", systemImage: "eye")
            }
            .disabled(originalImage == nil)
        }
    }
    
    private var toastOverlay: some View {
        Group {
            if showSavedToast {
                Text("Saved")
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(
                        Capsule().stroke(Color.secondary.opacity(0.25), lineWidth: 1)
                    )
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .transition(.opacity)
            }
        }
    }
    
    // MARK: - Methods
    
    private func pickImage() {
        if selectedSource == .camera && !UIImagePickerController.isSourceTypeAvailable(.camera) {
            errorMessage = "Camera is not available on this device. Switch to Photo Library."
            showError = true
            return
        }
        
        if selectedSource == .camera {
            switch AVCaptureDevice.authorizationStatus(for: .video) {
            case .denied, .restricted:
                errorMessage = "Camera permission denied. Enable it in Settings > Privacy > Camera."
                showError = true
                return
            case .notDetermined:
                break
            case .authorized:
                break
            @unknown default:
                break
            }
        }
        
        showingPicker = true
    }
    
    private func applyFilter() {
        guard let base = originalImage else {
            processedImage = nil
            return
        }
        processedImage = processor.apply(filter: selectedFilter, intensity: intensity, to: base)
    }
    
    private func saveImage() {
        guard let imageToSave = (processedImage ?? originalImage) else { return }
        saver.writeToPhotoAlbum(image: imageToSave) { error in
            if let error = error {
                saveMessage = "Failed to save: \(error.localizedDescription)"
            } else {
                saveMessage = "Image saved to Photos."
                let gen = UINotificationFeedbackGenerator()
                gen.notificationOccurred(.success)
                withAnimation { showSavedToast = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                    showSavedToast = false
                }
            }
            showSaveAlert = true
        }
    }
}

#Preview {
    CameraPlusView()
}
