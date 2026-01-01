//
//  AuthState.swift
//  DijieAuthMock
//
//  Authentication state machine
//

import Foundation

enum AuthState {
    case phoneEntry
    case verification
    case successMoment
    case authenticated
}

