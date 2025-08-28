

describe('Race Flow', () => {
  it('should connect wallet and start race', () => {
    cy.visit('/');
    cy.get('button:contains("Connect Wallet")').click();
    cy.get('button:contains("Start Race")').click();
    cy.get('.race-status').should('contain', 'Race started');
  });
});

