//
//  HistoryView.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import SwiftUI
import CoreData

struct HistoryView: View {
    @StateObject private var viewModel: HistoryViewModel
    
    init(viewModel: HistoryViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    @State private var showingDeleteConfirmation = false
    @State private var sessionToDelete: ScanSession?
    
    var body: some View {
        NavigationView {
            VStack {
                if viewModel.scanSessions.isEmpty {
                    EmptyStateView(
                        systemImage: "clock",
                        title: StringResources.historyEmptyTitle,
                        subtitle: StringResources.historyEmptySubtitle
                    )
                } else {
                    historyList
                }
            }
            .navigationTitle(StringResources.historyTitle)
            .searchable(text: $viewModel.searchText)
            .onChange(of: viewModel.searchText) { newValue in
                viewModel.filterSessions(by: newValue)
            }
            .onAppear {
                viewModel.loadSessions()
            }
            .refreshable {
                viewModel.loadSessions()
            }
        }
    }
    
    private var emptyStateView: some View { EmptyView() }
    
    private var historyList: some View {
        List {
            ForEach(viewModel.scanSessions) { session in
                NavigationLink {
                    SessionDetailBuilder().build(session: session)
                } label: {
                    HistoryRowView(session: session, deviceCount: viewModel.getDeviceCount(for: session))
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        sessionToDelete = session
                        showingDeleteConfirmation = true
                    } label: {
                        Label(StringResources.delete, systemImage: "trash")
                    }
                }
            }
        }
        .confirmationDialog(StringResources.deleteSessionQuestion, isPresented: $showingDeleteConfirmation, titleVisibility: .visible) {
            Button(StringResources.delete, role: .destructive) {
                if let session = sessionToDelete {
                    viewModel.deleteSession(session)
                }
            }
            Button(StringResources.cancel, role: .cancel) { }
        }
    }
}

struct HistoryRowView: View {
    let session: ScanSession
    let deviceCount: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(session.timestamp?.formatted(date: .abbreviated, time: .shortened) ?? "Unknown")
                    .font(.headline)
                
                Spacer()
                
                Label("\(deviceCount)", systemImage: "server.rack")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    HistoryBuilder().build()
}


