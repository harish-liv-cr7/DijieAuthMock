//
//  CountryPickerSheet.swift
//  DijieAuthMock
//
//  Country selection sheet
//

import SwiftUI

struct CountryPickerSheet: View {
    @Binding var selectedCountry: Country
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(Country.all) { country in
                    Button(action: {
                        Haptics.shared.select()
                        withAnimation(.easeOut(duration: 0.2)) {
                            selectedCountry = country
                        }
                        dismiss()
                    }) {
                        HStack(spacing: 16) {
                            Text(country.flag)
                                .font(.system(size: 32))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(country.name)
                                    .font(.system(size: 17))
                                    .foregroundColor(AppColors.textPrimary)
                                
                                Text(country.dialCode)
                                    .font(.system(size: 14))
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            
                            Spacer()
                            
                            if country.id == selectedCountry.id {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(AppColors.accentBlue)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .listRowBackground(AppColors.surface)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(AppColors.background)
            .navigationTitle("Select Country")
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(.dark)
    }
}

